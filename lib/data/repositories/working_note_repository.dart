// import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../models/working_note_model.dart';

class WorkingNoteRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Get today's working note
  Future<WorkingNoteModel?> getTodayNote() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'working_notes',
      where: 'DATE(date) = DATE(?)',
      whereArgs: [DateTime.now().toIso8601String()],
      limit: 1,
    );
    
    if (maps.isEmpty) return null;
    return WorkingNoteModel.fromMap(maps.first);
  }

  // Get note by date
  Future<WorkingNoteModel?> getNoteByDate(DateTime date) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'working_notes',
      where: 'DATE(date) = DATE(?)',
      whereArgs: [date.toIso8601String()],
      limit: 1,
    );
    
    if (maps.isEmpty) return null;
    return WorkingNoteModel.fromMap(maps.first);
  }

  // Save or update note
  Future<int> saveNote(WorkingNoteModel note) async {
    final db = await _dbHelper.database;
    
    // Check if note exists for this date
    final existing = await getNoteByDate(note.date);
    
    if (existing != null) {
      // Update existing note
      await db.update(
        'working_notes',
        note.toMap(),
        where: 'id = ?',
        whereArgs: [existing.id],
      );
      return existing.id!;
    } else {
      // Insert new note
      return await db.insert('working_notes', note.toMap());
    }
  }

  // Delete note
  Future<void> deleteNote(int id) async {
    final db = await _dbHelper.database;
    await db.delete('working_notes', where: 'id = ?', whereArgs: [id]);
  }

  // Get recent notes (last 7 days)
  Future<List<WorkingNoteModel>> getRecentNotes({int days = 7}) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT * FROM working_notes 
      WHERE DATE(date) >= DATE(?, '-$days days')
      ORDER BY date DESC
    ''', [DateTime.now().toIso8601String()]);
    
    return List.generate(maps.length, (i) => WorkingNoteModel.fromMap(maps[i]));
  }
}
