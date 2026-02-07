import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart' as app_utils;
import '../../models/trip.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/trip_viewmodel.dart';
import '../add_edit_trip/add_edit_trip_screen.dart';
import '../auth/login_screen.dart';
import '../trip_details/trip_details_screen.dart';

/// الشاشة الرئيسية - عرض الرحلات والإحصائيات
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _sortBy = 'start_date';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AuthViewModel>().logout();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  void _showSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.sort_by_alpha),
              title: const Text('حسب الاسم'),
              onTap: () {
                context.read<TripViewModel>().searchAndFilter(
                      sortBy: 'name',
                      sortAscending: true,
                    );
                Navigator.pop(context);
                setState(() => _sortBy = 'name');
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_on),
              title: const Text('حسب الوجهة'),
              onTap: () {
                context.read<TripViewModel>().searchAndFilter(
                      sortBy: 'destination',
                      sortAscending: true,
                    );
                Navigator.pop(context);
                setState(() => _sortBy = 'destination');
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('حسب تاريخ البداية'),
              onTap: () {
                context.read<TripViewModel>().searchAndFilter(
                      sortBy: 'start_date',
                      sortAscending: false,
                    );
                Navigator.pop(context);
                setState(() => _sortBy = 'start_date');
              },
            ),
            ListTile(
              leading: const Icon(Icons.attach_money),
              title: const Text('حسب الميزانية'),
              onTap: () {
                context.read<TripViewModel>().searchAndFilter(
                      sortBy: 'budget',
                      sortAscending: false,
                    );
                Navigator.pop(context);
                setState(() => _sortBy = 'budget');
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'بحث عن رحلة...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  context.read<TripViewModel>().searchAndFilter(
                        searchQuery: value,
                        sortBy: _sortBy,
                        sortAscending: false,
                      );
                },
              )
            : Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'تسجيل الخروج',
            onPressed: () => _logout(context),
          ),
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  context.read<TripViewModel>().searchAndFilter(
                        searchQuery: '',
                        sortBy: _sortBy,
                        sortAscending: false,
                      );
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: () => _showSortBottomSheet(context),
          ),
        ],
      ),
      body: Consumer<TripViewModel>(
        builder: (context, viewModel, _) {
          if (viewModel.isLoading && viewModel.trips.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.error != null && viewModel.trips.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(
                    'حدث خطأ: ${viewModel.error}',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          if (viewModel.trips.isEmpty) {
            return _buildEmptyState(context);
          }

          return RefreshIndicator(
            onRefresh: () => viewModel.loadTrips(),
            child: Column(
              children: [
                _buildStatsBar(viewModel),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: viewModel.trips.length,
                    itemBuilder: (context, index) {
                      return _TripCard(
                        trip: viewModel.trips[index],
                        onTap: () => _navigateToTripDetails(
                            context, viewModel.trips[index]),
                        onDelete: () => _confirmDelete(
                            context, viewModel, viewModel.trips[index]),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddTrip(context),
        icon: const Icon(Icons.add),
        label: const Text('رحلة جديدة'),
      ),
    );
  }

  Widget _buildStatsBar(TripViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(
            icon: Icons.flight,
            value: '${viewModel.totalTrips}',
            label: 'رحلات',
          ),
          _StatItem(
            icon: Icons.today,
            value: '${viewModel.trips.length}',
            label: 'معروض',
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.luggage_rounded,
            size: 120,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 24),
          Text(
            'لا توجد رحلات بعد',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'اضغط على زر "رحلة جديدة" للبدء',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  void _navigateToAddTrip(BuildContext context) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditTripScreen(),
      ),
    );
    if (result == true && context.mounted) {
      context.read<TripViewModel>().loadTrips();
    }
  }

  void _navigateToTripDetails(BuildContext context, Trip trip) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => TripDetailsScreen(trip: trip),
      ),
    );
    if (result == true && context.mounted) {
      context.read<TripViewModel>().loadTrips();
    }
  }

  Future<void> _confirmDelete(
      BuildContext context, TripViewModel viewModel, Trip trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
            'هل أنت متأكد من حذف رحلة "${trip.name}"؟ سيتم حذف جميع الأنشطة والمصروفات والملاحظات المرتبطة بها.'),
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
      await viewModel.deleteTrip(trip.id!);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف الرحلة بنجاح')),
        );
      }
    }
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 24, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(width: 4),
        Text(label),
      ],
    );
  }
}

class _TripCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _TripCard({
    required this.trip,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trip.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 16),
                            const SizedBox(width: 4),
                            Text(trip.destination),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => [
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
                ],
              ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(app_utils.AppDateUtils.toDisplayString(trip.startDate)),
                  Text(app_utils.AppDateUtils.toDisplayString(trip.endDate)),
                  Text(
                    '${trip.budget.toStringAsFixed(0)} ر.س',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
