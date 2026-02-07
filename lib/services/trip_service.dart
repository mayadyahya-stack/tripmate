import 'package:sqflite/sqflite.dart';
import '../core/database/database_helper.dart';
import '../models/trip.dart';

/// خدمة إدارة الرحلات - CRUD كامل
class TripService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertTrip(Trip trip) async {
    final db = await _dbHelper.database;
    return await db.insert('trips', trip.toMap());
  }

  Future<List<Trip>> getAllTrips() async {
    final db = await _dbHelper.database;
    final maps = await db.query('trips', orderBy: 'start_date DESC');
    return maps.map((map) => Trip.fromMap(map)).toList();
  }

  Future<List<Trip>> searchTrips(String query) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'trips',
      where: 'name LIKE ? OR destination LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'start_date DESC',
    );
    return maps.map((map) => Trip.fromMap(map)).toList();
  }

  Future<List<Trip>> getTripsFiltered({
    String? searchQuery,
    String? sortBy,
    bool ascending = true,
  }) async {
    List<Trip> trips;
    if (searchQuery != null && searchQuery.isNotEmpty) {
      trips = await searchTrips(searchQuery);
    } else {
      trips = await getAllTrips();
    }

    if (sortBy != null) {
      switch (sortBy) {
        case 'name':
          trips.sort((a, b) => ascending
              ? a.name.compareTo(b.name)
              : b.name.compareTo(a.name));
          break;
        case 'destination':
          trips.sort((a, b) => ascending
              ? a.destination.compareTo(b.destination)
              : b.destination.compareTo(a.destination));
          break;
        case 'start_date':
          trips.sort((a, b) => ascending
              ? a.startDate.compareTo(b.startDate)
              : b.startDate.compareTo(a.startDate));
          break;
        case 'budget':
          trips.sort((a, b) => ascending
              ? a.budget.compareTo(b.budget)
              : b.budget.compareTo(a.budget));
          break;
      }
    }

    return trips;
  }

  Future<Trip?> getTripById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query('trips', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Trip.fromMap(maps.first);
  }

  Future<int> updateTrip(Trip trip) async {
    final db = await _dbHelper.database;
    return await db.update(
      'trips',
      trip.toMap(),
      where: 'id = ?',
      whereArgs: [trip.id],
    );
  }

  Future<int> deleteTrip(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('trips', where: 'id = ?', whereArgs: [id]);
  }
}
