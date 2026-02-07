import 'package:sqflite/sqflite.dart';
import '../core/database/database_helper.dart';
import '../models/activity.dart';

/// خدمة إدارة الأنشطة اليومية
class ActivityService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertActivity(Activity activity) async {
    final db = await _dbHelper.database;
    return await db.insert('activities', activity.toMap());
  }

  Future<List<Activity>> getActivitiesByTrip(int tripId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'activities',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'day_number ASC, time ASC',
    );
    return maps.map((map) => Activity.fromMap(map)).toList();
  }

  Future<Map<int, List<Activity>>> getActivitiesGroupedByDay(int tripId) async {
    final activities = await getActivitiesByTrip(tripId);
    final grouped = <int, List<Activity>>{};
    for (final activity in activities) {
      grouped.putIfAbsent(activity.dayNumber, () => []).add(activity);
    }
    return grouped;
  }

  Future<Activity?> getActivityById(int id) async {
    final db = await _dbHelper.database;
    final maps =
        await db.query('activities', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Activity.fromMap(maps.first);
  }

  Future<int> updateActivity(Activity activity) async {
    final db = await _dbHelper.database;
    return await db.update(
      'activities',
      activity.toMap(),
      where: 'id = ?',
      whereArgs: [activity.id],
    );
  }

  Future<int> deleteActivity(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('activities', where: 'id = ?', whereArgs: [id]);
  }
}
