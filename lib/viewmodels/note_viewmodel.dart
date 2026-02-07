import 'package:flutter/foundation.dart';
import '../models/note.dart';
import '../services/note_service.dart';

/// ViewModel لإدارة الملاحظات
class NoteViewModel extends ChangeNotifier {
  final NoteService _noteService = NoteService();

  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  NoteCategory? _filterCategory;

  List<Note> get notes => _filteredNotes;
  List<Note> get allNotes => _notes;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  NoteCategory? get filterCategory => _filterCategory;

  Future<void> loadNotes(int tripId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notes = await _noteService.getNotesByTrip(tripId);
      _applyFilters();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _applyFilters() {
    _filteredNotes = _notes.where((note) {
      final matchesSearch = _searchQuery.isEmpty ||
          note.content.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _filterCategory == null || note.category == _filterCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  Future<void> searchAndFilter(int tripId,
      {String? searchQuery, NoteCategory? category}) async {
    if (searchQuery != null) _searchQuery = searchQuery;
    if (category != null) _filterCategory = category;

    try {
      _filteredNotes = await _noteService.getNotesFiltered(tripId,
          searchQuery: _searchQuery.isNotEmpty ? _searchQuery : null,
          category: _filterCategory);
    } catch (e) {
      _error = e.toString();
    }
    notifyListeners();
  }

  Future<int> addNote(Note note) async {
    try {
      final id = await _noteService.insertNote(note);
      await loadNotes(note.tripId);
      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateNote(Note note) async {
    try {
      await _noteService.updateNote(note);
      await loadNotes(note.tripId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteNote(int id, int tripId) async {
    try {
      await _noteService.deleteNote(id);
      await loadNotes(tripId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
