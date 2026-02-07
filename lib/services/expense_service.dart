import 'package:sqflite/sqflite.dart';
import '../core/database/database_helper.dart';
import '../models/expense.dart';

/// خدمة إدارة المصروفات والميزانية
class ExpenseService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertExpense(Expense expense) async {
    final db = await _dbHelper.database;
    return await db.insert('expenses', expense.toMap());
  }

  Future<List<Expense>> getExpensesByTrip(int tripId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'expenses',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'expense_date DESC, created_at DESC',
    );
    return maps.map((map) => Expense.fromMap(map)).toList();
  }

  Future<double> getTotalExpenses(int tripId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM expenses WHERE trip_id = ?',
      [tripId],
    );
    final total = result.first['total'];
    return total != null ? (total as num).toDouble() : 0.0;
  }

  Future<Map<ExpenseCategory, double>> getExpensesByCategory(int tripId) async {
    final expenses = await getExpensesByTrip(tripId);
    final byCategory = <ExpenseCategory, double>{};
    for (final category in ExpenseCategory.values) {
      byCategory[category] = 0;
    }
    for (final expense in expenses) {
      byCategory[expense.category] =
          (byCategory[expense.category] ?? 0) + expense.amount;
    }
    return byCategory;
  }

  Future<int> deleteExpense(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }
}
