import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/date_utils.dart' as app_utils;
import '../../../models/activity.dart';
import '../../../models/trip.dart';
import '../../../viewmodels/activity_viewmodel.dart';
import 'add_activity_bottom_sheet.dart';

/// تبويب الأنشطة اليومية
class ActivitiesTab extends StatefulWidget {
  final Trip trip;

  const ActivitiesTab({super.key, required this.trip});

  @override
  State<ActivitiesTab> createState() => _ActivitiesTabState();
}

class _ActivitiesTabState extends State<ActivitiesTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ActivityViewModel>().loadActivities(widget.trip.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ActivityViewModel>(
      builder: (context, viewModel, _) {
        if (viewModel.isLoading && viewModel.activitiesByDay.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final grouped = viewModel.activitiesByDay;
        final sortedDays = grouped.keys.toList()..sort();

        if (sortedDays.isEmpty) {
          return _buildEmptyState(context);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: sortedDays.length,
          itemBuilder: (context, index) {
            final day = sortedDays[index];
            final activities = grouped[day]!;
            return _DayExpansionTile(
              dayNumber: day,
              activities: activities,
              trip: widget.trip,
              onAddActivity: () => _showAddActivitySheet(context, day),
              onToggleComplete: (activity) =>
                  viewModel.toggleActivityCompletion(activity),
              onDelete: (activity) => _confirmDeleteActivity(
                  context, viewModel, activity),
              onEdit: (activity) => _showEditActivitySheet(context, activity),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد أنشطة',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'اضغط على زر الإضافة لإضافة نشاط',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _showAddActivitySheet(context, 1),
            icon: const Icon(Icons.add),
            label: const Text('إضافة نشاط'),
          ),
        ],
      ),
    );
  }

  void _showAddActivitySheet(BuildContext context, int dayNumber) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddActivityBottomSheet(
        trip: widget.trip,
        dayNumber: dayNumber,
        onSaved: () {
          context.read<ActivityViewModel>().loadActivities(widget.trip.id!);
        },
      ),
    );
  }

  void _showEditActivitySheet(BuildContext context, Activity activity) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddActivityBottomSheet(
        trip: widget.trip,
        dayNumber: activity.dayNumber,
        activity: activity,
        onSaved: () {
          context.read<ActivityViewModel>().loadActivities(widget.trip.id!);
        },
      ),
    );
  }

  Future<void> _confirmDeleteActivity(
      BuildContext context, ActivityViewModel viewModel, Activity activity) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
            'هل أنت متأكد من حذف النشاط "${activity.title}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await viewModel.deleteActivity(activity.id!, activity.tripId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف النشاط')),
        );
      }
    }
  }
}

class _DayExpansionTile extends StatelessWidget {
  final int dayNumber;
  final List<Activity> activities;
  final Trip trip;
  final VoidCallback onAddActivity;
  final ValueChanged<Activity> onToggleComplete;
  final ValueChanged<Activity> onDelete;
  final ValueChanged<Activity> onEdit;

  const _DayExpansionTile({
    required this.dayNumber,
    required this.activities,
    required this.trip,
    required this.onAddActivity,
    required this.onToggleComplete,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final date = activities.isNotEmpty
        ? app_utils.AppDateUtils.toDisplayString(activities.first.activityDate)
        : '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Text('$dayNumber'),
        ),
        title: Text(app_utils.AppDateUtils.getDayLabel(dayNumber)),
        subtitle: Text(date),
        trailing: IconButton(
          icon: const Icon(Icons.add),
          onPressed: onAddActivity,
        ),
        children: activities
            .map((activity) => CheckboxListTile(
                  value: activity.isCompleted,
                  onChanged: (_) => onToggleComplete(activity),
                  title: Text(
                    activity.title,
                    style: TextStyle(
                      decoration: activity.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (activity.time.isNotEmpty)
                        Text('⏰ ${activity.time}'),
                      if (activity.location != null &&
                          activity.location!.isNotEmpty)
                        Text('📍 ${activity.location}'),
                    ],
                  ),
                  secondary: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') onEdit(activity);
                      if (value == 'delete') onDelete(activity);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit),
                            SizedBox(width: 8),
                            Text('تعديل'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('حذف', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }
}
