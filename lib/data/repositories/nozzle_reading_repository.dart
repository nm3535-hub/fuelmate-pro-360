// import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../models/nozzle_reading_model.dart';

class NozzleReadingRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Get last closing reading for a nozzle
  Future<double?> getLastClosingReading(int nozzleId, DateTime beforeDate) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'nozzle_readings',
      where: 'nozzle_id = ? AND DATE(date) < DATE(?)',
      whereArgs: [nozzleId, beforeDate.toIso8601String()],
      orderBy: 'date DESC',
      limit: 1,
    );
    
    if (maps.isEmpty) return null;
    return maps.first['closing_reading'] as double?;
  }

  // Get reading for specific nozzle and shift
  Future<NozzleReadingModel?> getReadingByNozzleAndShift(
    int nozzleId,
    int shiftId,
  ) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'nozzle_readings',
      where: 'nozzle_id = ? AND shift_id = ?',
      whereArgs: [nozzleId, shiftId],
      limit: 1,
    );
    
    if (maps.isEmpty) return null;
    return NozzleReadingModel.fromMap(maps.first);
  }

  // Save nozzle reading
  Future<int> saveReading(NozzleReadingModel reading) async {
    final db = await _dbHelper.database;
    
    // Check if reading already exists for this nozzle and shift
    final existing = await getReadingByNozzleAndShift(
      reading.nozzleId,
      reading.shiftId,
    );
    
    if (existing != null) {
      // Update existing reading
      await db.update(
        'nozzle_readings',
        reading.toMap(),
        where: 'id = ?',
        whereArgs: [existing.id],
      );
      return existing.id!;
    } else {
      // Insert new reading
      return await db.insert('nozzle_readings', reading.toMap());
    }
  }

  // Override opening reading (Admin only)
  Future<void> overrideOpening({
    required int nozzleId,
    required int shiftId,
    required double newOpening,
    required String reason,
    required int adminId,
  }) async {
    final db = await _dbHelper.database;
    
    final existing = await getReadingByNozzleAndShift(nozzleId, shiftId);
    
    if (existing != null) {
      final updated = existing.copyWith(
        openingReading: newOpening,
        isOpeningManual: true,
        manualOpeningReason: reason,
        approvedBy: adminId,
      );
      
      await db.update(
        'nozzle_readings',
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [existing.id],
      );
    }
  }

  // Get all readings for a shift
  Future<List<NozzleReadingModel>> getReadingsByShift(int shiftId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'nozzle_readings',
      where: 'shift_id = ?',
      whereArgs: [shiftId],
      orderBy: 'nozzle_id ASC',
    );
    
    return List.generate(maps.length, (i) => NozzleReadingModel.fromMap(maps[i]));
  }

  // Get readings by date range
  Future<List<NozzleReadingModel>> getReadingsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'nozzle_readings',
      where: 'DATE(date) BETWEEN DATE(?) AND DATE(?)',
      whereArgs: [startDate.toIso8601String(), endDate.toIso8601String()],
      orderBy: 'date DESC, nozzle_id ASC',
    );
    
    return List.generate(maps.length, (i) => NozzleReadingModel.fromMap(maps[i]));
  }

  // Delete reading
  Future<void> deleteReading(int id) async {
    final db = await _dbHelper.database;
    await db.delete('nozzle_readings', where: 'id = ?', whereArgs: [id]);
  }
}
