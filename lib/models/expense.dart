/// تصنيفات المصروفات
enum ExpenseCategory {
  accommodation('سكن', 'accommodation'),
  transport('مواصلات', 'transport'),
  food('طعام', 'food'),
  entertainment('ترفيه', 'entertainment'),
  other('أخرى', 'other');

  final String arabicName;
  final String value;
  const ExpenseCategory(this.arabicName, this.value);

  static ExpenseCategory fromString(String value) {
    return ExpenseCategory.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ExpenseCategory.other,
    );
  }
}

/// نموذج المصروف
class Expense {
  final int? id;
  final int tripId;
  final double amount;
  final ExpenseCategory category;
  final String? description;
  final DateTime expenseDate;
  final DateTime createdAt;

  Expense({
    this.id,
    required this.tripId,
    required this.amount,
    required this.category,
    this.description,
    required this.expenseDate,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trip_id': tripId,
      'amount': amount,
      'category': category.value,
      'description': description,
      'expense_date': expenseDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as int?,
      tripId: map['trip_id'] as int,
      amount: (map['amount'] as num).toDouble(),
      category: ExpenseCategory.fromString(map['category'] as String),
      description: map['description'] as String?,
      expenseDate: DateTime.parse(map['expense_date'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
