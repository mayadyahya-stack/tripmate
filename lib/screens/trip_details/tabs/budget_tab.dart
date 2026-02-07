import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/expense.dart';
import '../../../models/trip.dart';
import '../../../viewmodels/budget_viewmodel.dart';
import 'add_expense_bottom_sheet.dart';

/// تبويب الميزانية والمصروفات
class BudgetTab extends StatefulWidget {
  final Trip trip;

  const BudgetTab({super.key, required this.trip});

  @override
  State<BudgetTab> createState() => _BudgetTabState();
}

class _BudgetTabState extends State<BudgetTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BudgetViewModel>().loadBudgetData(widget.trip);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BudgetViewModel>(
      builder: (context, viewModel, _) {
        if (viewModel.currentTrip?.id != widget.trip.id) {
          viewModel.loadBudgetData(widget.trip);
        }

        if (viewModel.isLoading && viewModel.expenses.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildBudgetCard(viewModel),
                const SizedBox(height: 24),
                _buildPieChart(viewModel),
                const SizedBox(height: 24),
                _buildExpensesSection(viewModel),
              ],
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton(
                onPressed: () => _showAddExpenseSheet(context),
                child: const Icon(Icons.add),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBudgetCard(BudgetViewModel viewModel) {
    final budget = viewModel.currentTrip?.budget ?? 0;
    final remaining = viewModel.remainingBudget;
    final spent = viewModel.totalExpenses;
    final percentage = viewModel.budgetPercentage;
    final isOverBudget = remaining < 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الميزانية',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${budget.toStringAsFixed(0)} ر.س',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'المتبقي',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${remaining.toStringAsFixed(0)} ر.س',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isOverBudget ? AppColors.error : AppColors.success,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: percentage > 1 ? 1 : percentage / 100,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(
                isOverBudget ? AppColors.error : AppColors.primary,
              ),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            Text(
              'تم صرف ${spent.toStringAsFixed(0)} ر.س (${percentage.toStringAsFixed(1)}%)',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPieChart(BudgetViewModel viewModel) {
    final categories = viewModel.expensesByCategory;
    final total = viewModel.totalExpenses;

    if (total <= 0) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(Icons.pie_chart_outline, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                'لا توجد مصروفات بعد',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }

    final categoryColors = <ExpenseCategory, Color>{
      ExpenseCategory.accommodation: AppColors.primary,
      ExpenseCategory.transport: AppColors.secondary,
      ExpenseCategory.food: AppColors.accent,
      ExpenseCategory.entertainment: Colors.purple,
      ExpenseCategory.other: Colors.orange,
    };

    final sections = categories.entries
        .where((e) => e.value > 0)
        .map((e) => PieChartSectionData(
              value: e.value,
              title: '${(e.value / total * 100).toStringAsFixed(0)}%',
              color: categoryColors[e.key] ?? AppColors.primary,
              radius: 80,
              titleStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ))
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'توزيع المصروفات',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: categories.entries
                  .where((e) => e.value > 0)
                  .map((e) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            color: categoryColors[e.key] ?? AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text('${e.key.arabicName}: ${e.value.toStringAsFixed(0)}'),
                        ],
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpensesSection(BudgetViewModel viewModel) {
    final expenses = viewModel.expenses;

    if (expenses.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.receipt_long, size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(
                  'لا توجد مصروفات مسجلة',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 8),
                Text(
                  'اضغط على + لإضافة مصروف',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المصروفات',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: expenses.length,
          itemBuilder: (context, index) {
            final expense = expenses[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(
                    _getCategoryIcon(expense.category),
                    color: AppColors.primary,
                  ),
                ),
                title: Text(expense.category.arabicName),
                subtitle: expense.description != null &&
                        expense.description!.isNotEmpty
                    ? Text(expense.description!)
                    : Text(
                        '${expense.expenseDate.year}/${expense.expenseDate.month}/${expense.expenseDate.day}',
                      ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${expense.amount.toStringAsFixed(0)} ر.س',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: AppColors.error),
                      onPressed: () => _confirmDeleteExpense(
                          context, viewModel, expense),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 80),
      ],
    );
  }

  IconData _getCategoryIcon(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.accommodation:
        return Icons.hotel;
      case ExpenseCategory.transport:
        return Icons.directions_car;
      case ExpenseCategory.food:
        return Icons.restaurant;
      case ExpenseCategory.entertainment:
        return Icons.movie;
      default:
        return Icons.more_horiz;
    }
  }

  void _showAddExpenseSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddExpenseBottomSheet(
        trip: widget.trip,
        onSaved: () {
          context.read<BudgetViewModel>().loadBudgetData(widget.trip);
        },
      ),
    );
  }

  Future<void> _confirmDeleteExpense(
      BuildContext context, BudgetViewModel viewModel, Expense expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
            'هل أنت متأكد من حذف مصروف ${expense.amount.toStringAsFixed(0)} ر.س؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await viewModel.deleteExpense(expense.id!);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف المصروف')),
        );
      }
    }
  }
}
