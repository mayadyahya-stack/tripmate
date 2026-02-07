import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../models/trip.dart';
import '../services/expense_service.dart';

/// ViewModel لإدارة الميزانية والمصروفات
class BudgetViewModel extends ChangeNotifier {
  final ExpenseService _expenseService = ExpenseService();

  List<Expense> _expenses = [];
  double _totalExpenses = 0;
  Map<ExpenseCategory, double> _expensesByCategory = {};
  Trip? _currentTrip;
  bool _isLoading = false;
  String? _error;

  List<Expense> get expenses => _expenses;
  double get totalExpenses => _totalExpenses;
  Map<ExpenseCategory, double> get expensesByCategory => _expensesByCategory;
  Trip? get currentTrip => _currentTrip;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get remainingBudget =>
      (_currentTrip?.budget ?? 0) - _totalExpenses;

  double get budgetPercentage =>
      _currentTrip != null && _currentTrip!.budget > 0
          ? (_totalExpenses / _currentTrip!.budget * 100).clamp(0.0, 100.0)
          : 0.0;

  Future<void> loadBudgetData(Trip trip) async {
    _currentTrip = trip;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _expenses = await _expenseService.getExpensesByTrip(trip.id!);
      _totalExpenses = await _expenseService.getTotalExpenses(trip.id!);
      _expensesByCategory =
          await _expenseService.getExpensesByCategory(trip.id!);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int> addExpense(Expense expense) async {
    try {
      final id = await _expenseService.insertExpense(expense);
      if (_currentTrip != null && expense.tripId == _currentTrip!.id) {
        await loadBudgetData(_currentTrip!);
      }
      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteExpense(int id) async {
    try {
      await _expenseService.deleteExpense(id);
      if (_currentTrip != null) {
        await loadBudgetData(_currentTrip!);
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
