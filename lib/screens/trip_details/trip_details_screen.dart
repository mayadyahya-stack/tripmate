import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/trip.dart';
import '../../viewmodels/activity_viewmodel.dart';
import '../../viewmodels/trip_viewmodel.dart';
import '../add_edit_trip/add_edit_trip_screen.dart';
import 'tabs/activities_tab.dart';
import 'tabs/add_activity_bottom_sheet.dart';
import 'tabs/budget_tab.dart';
import 'tabs/notes_tab.dart';

/// شاشة تفاصيل الرحلة مع تبويبات الأنشطة والميزانية والملاحظات
class TripDetailsScreen extends StatefulWidget {
  final Trip trip;

  const TripDetailsScreen({super.key, required this.trip});

  @override
  State<TripDetailsScreen> createState() => _TripDetailsScreenState();
}

class _TripDetailsScreenState extends State<TripDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Trip? _currentTrip;
  void _onTabChanged() => setState(() {});

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
    _currentTrip = widget.trip;
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshTrip() async {
    final viewModel = context.read<TripViewModel>();
    final updated = await viewModel.getTripById(widget.trip.id!);
    if (updated != null && mounted) {
      setState(() => _currentTrip = updated);
    }
  }

  Future<void> _editTrip() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditTripScreen(trip: _currentTrip),
      ),
    );
    if (result == true || mounted) {
      await _refreshTrip();
    }
  }

  Future<void> _deleteTrip() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
            'هل أنت متأكد من حذف رحلة "${_currentTrip!.name}"؟ سيتم حذف جميع البيانات المرتبطة بها.'),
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

    if (confirmed == true && mounted) {
      await context.read<TripViewModel>().deleteTrip(_currentTrip!.id!);
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف الرحلة بنجاح')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = _currentTrip ?? widget.trip;

    return Scaffold(
      appBar: AppBar(
        title: Text(trip.name),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.event_note), text: 'أنشطة'),
            Tab(icon: Icon(Icons.account_balance_wallet), text: 'ميزانية'),
            Tab(icon: Icon(Icons.note), text: 'ملاحظات'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editTrip,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteTrip,
          ),
        ],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton(
              onPressed: () {
                final activityViewModel =
                    context.read<ActivityViewModel>();
                final maxDay = activityViewModel.activitiesByDay.keys
                        .fold<int>(0, (a, b) => a > b ? a : b) +
                    1;
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (context) => AddActivityBottomSheet(
                    trip: _currentTrip ?? widget.trip,
                    dayNumber: maxDay.clamp(1, widget.trip.durationInDays),
                    onSaved: () {
                      activityViewModel.loadActivities(widget.trip.id!);
                    },
                  ),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
      body: TabBarView(
        controller: _tabController,
        children: [
          ActivitiesTab(trip: trip),
          BudgetTab(trip: trip),
          NotesTab(trip: trip),
        ],
      ),
    );
  }
}
