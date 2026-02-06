import '../../../../core/database/database_helper.dart';

class AuditRepository {
  final DatabaseHelper _dbHelper;

  AuditRepository(this._dbHelper);

  Future<int> logAction({
    required int? userId,
    required String action,
    String? details,
  }) async {
    return await _dbHelper.insert('audit_logs', {
      'user_id': userId,
      'action': action,
      'details': details,
      // 'timestamp': DEFAULT CURRENT_TIMESTAMP in DB
    });
  }

  Future<List<Map<String, dynamic>>> getLogs({int limit = 100}) async {
    final db = await _dbHelper.database;
    return await db.query(
      'audit_logs',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
  }
}
