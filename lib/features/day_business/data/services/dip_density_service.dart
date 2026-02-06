import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../../../core/database/database_helper.dart';
import '../models/dip_data_model.dart';

class DipDensityService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Save multiple dip entries (Batch Save)
  Future<void> saveDipEntries(List<DipDataModel> entries) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (var entry in entries) {
        batch.insert('dip_entries', entry.toMap());
      }
      await batch.commit(noResult: true);
    });
  }

  // Get Dip/Density Records for a specific Date
  Future<List<DipDataModel>> getDipEntriesByDate(DateTime date) async {
    final db = await _dbHelper.database;
    final dateStr = date.toIso8601String().split('T')[0]; // Compare by YYYY-MM-DD

    // Join with Tanks and Products for display names
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT 
        d.*,
        t.name as tank_name,
        p.name as product_name
      FROM dip_entries d
      LEFT JOIN tanks t ON d.tank_id = t.id
      LEFT JOIN products p ON d.product_id = p.id
      WHERE d.date LIKE '$dateStr%'
      ORDER BY d.created_at DESC
    ''');

    return List.generate(maps.length, (i) {
      return DipDataModel.fromMap(maps[i]);
    });
  }

  // Get Last entries (History)
  Future<List<DipDataModel>> getRecentHistory({int limit = 50}) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT 
        d.*,
        t.name as tank_name,
        p.name as product_name
      FROM dip_entries d
      LEFT JOIN tanks t ON d.tank_id = t.id
      LEFT JOIN products p ON d.product_id = p.id
      ORDER BY d.date DESC, d.created_at DESC
      LIMIT ?
    ''', [limit]);

    return List.generate(maps.length, (i) {
      return DipDataModel.fromMap(maps[i]);
    });
  }
}
