import '../../core/database/database_helper.dart';
import '../models/ro_settings_model.dart';

class ROSettingsRepository {
  final DatabaseHelper _db;

  ROSettingsRepository(this._db);

  /// Get RO settings (always returns first record)
  Future<ROSettingsModel?> getSettings() async {
    final db = await _db.database;
    final res = await db.query('ro_settings', limit: 1);
    
    if (res.isEmpty) {
      // Create default if not exists
      await _createDefault();
      return await getSettings();
    }
    
    return ROSettingsModel.fromMap(res.first);
  }

  /// Update RO settings
  Future<int> saveSettings(ROSettingsModel settings) async {
    final db = await _db.database;
    final data = settings.toMap();
    data.remove('id'); // Ensure we don't try to set ID to null
    data['updated_at'] = DateTime.now().toIso8601String();
    
    // Always update first record
    return await db.update(
      'ro_settings',
      data,
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  /// Create default RO settings
  Future<void> _createDefault() async {
    final db = await _db.database;
    await db.insert('ro_settings', {
      'ro_name': 'My Petrol Pump',
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
}
