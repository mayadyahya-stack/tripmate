import 'package:flutter/foundation.dart';
import '../models/activity.dart';
import '../services/activity_service.dart';

/// ViewModel لإدارة الأنشطة اليومية
class ActivityViewModel extends ChangeNotifier {
  final ActivityService _activityService = ActivityService();

  Map<int, List<Activity>> _activitiesByDay = {};
  bool _isLoading = false;
  String? _error;

  Map<int, List<Activity>> get activitiesByDay => _activitiesByDay;
  List<Activity> get allActivities =>
      _activitiesByDay.values.expand((e) => e).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadActivities(int tripId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _activitiesByDay = await _activityService.getActivitiesGroupedByDay(tripId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int> addActivity(Activity activity) async {
    try {
      final id = await _activityService.insertActivity(activity);
      await loadActivities(activity.tripId);
      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateActivity(Activity activity) async {
    try {
      await _activityService.updateActivity(activity);
      await loadActivities(activity.tripId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleActivityCompletion(Activity activity) async {
    await updateActivity(
      activity.copyWith(isCompleted: !activity.isCompleted),
    );
  }

  Future<void> deleteActivity(int id, int tripId) async {
    try {
      await _activityService.deleteActivity(id);
      await loadActivities(tripId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
