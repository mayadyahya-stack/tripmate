import 'package:flutter/foundation.dart';
import '../models/trip.dart';
import '../services/trip_service.dart';

/// ViewModel لإدارة الرحلات مع Provider
class TripViewModel extends ChangeNotifier {
  final TripService _tripService = TripService();

  List<Trip> _trips = [];
  List<Trip> _filteredTrips = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _sortBy = 'start_date';
  bool _sortAscending = false;

  List<Trip> get trips => _filteredTrips;
  List<Trip> get allTrips => _trips;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get sortBy => _sortBy;
  bool get sortAscending => _sortAscending;

  int get totalTrips => _trips.length;

  Future<void> loadTrips() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _trips = await _tripService.getAllTrips();
      await _applyFilters();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchAndFilter({
    String? searchQuery,
    String? sortBy,
    bool? sortAscending,
  }) async {
    if (searchQuery != null) _searchQuery = searchQuery;
    if (sortBy != null) _sortBy = sortBy;
    if (sortAscending != null) _sortAscending = sortAscending;

    _isLoading = true;
    notifyListeners();

    try {
      _filteredTrips = await _tripService.getTripsFiltered(
        searchQuery: _searchQuery.isNotEmpty ? _searchQuery : null,
        sortBy: _sortBy,
        ascending: _sortAscending,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _applyFilters() async {
    await searchAndFilter();
  }

  Future<Trip?> getTripById(int id) async {
    return await _tripService.getTripById(id);
  }

  Future<int> addTrip(Trip trip) async {
    try {
      final id = await _tripService.insertTrip(trip);
      await loadTrips();
      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateTrip(Trip trip) async {
    try {
      await _tripService.updateTrip(trip);
      await loadTrips();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteTrip(int id) async {
    try {
      await _tripService.deleteTrip(id);
      await loadTrips();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
