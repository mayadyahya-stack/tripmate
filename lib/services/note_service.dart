import 'package:sqflite/sqflite.dart';
import '../core/database/database_helper.dart';
import '../models/note.dart';

/// خدمة إدارة الملاحظات
class NoteService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertNote(Note note) async {
    final db = await _dbHelper.database;
    return await db.insert('notes', note.toMap());
  }

  Future<List<Note>> getNotesByTrip(int tripId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'notes',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => Note.fromMap(map)).toList();
  }

  Future<List<Note>> searchNotes(int tripId, String query) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'notes',
      where: 'trip_id = ? AND content LIKE ?',
      whereArgs: [tripId, '%$query%'],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => Note.fromMap(map)).toList();
  }

  Future<List<Note>> getNotesFiltered(int tripId,
      {String? searchQuery, NoteCategory? category}) async {
    List<Note> notes = await getNotesByTrip(tripId);

    if (searchQuery != null && searchQuery.isNotEmpty) {
      notes = notes
          .where((n) =>
              n.content.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }

    if (category != null) {
      notes = notes.where((n) => n.category == category).toList();
    }

    return notes;
  }

  Future<Note?> getNoteById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query('notes', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Note.fromMap(maps.first);
  }

  Future<int> updateNote(Note note) async {
    final db = await _dbHelper.database;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
