// import 'package:sqflite/sqflite.dart'; // Removed
import '../../core/database/database_helper.dart';
import '../models/alert_model.dart';

class AlertRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Get all active (unread) alerts
  Future<List<AlertModel>> getActiveAlerts() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'alerts',
      where: 'is_read = ?',
      whereArgs: [0],
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) => AlertModel.fromMap(maps[i]));
  }

  // Get all alerts (including read)
  Future<List<AlertModel>> getAllAlerts() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'alerts',
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) => AlertModel.fromMap(maps[i]));
  }

  // Get unread count
  Future<int> getUnreadCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM alerts WHERE is_read = 0',
    );
    // Mimic Sqflite.firstIntValue used previously
    if (result.isNotEmpty && result.first.values.isNotEmpty) {
      return result.first.values.first as int? ?? 0;
    }
    return 0;
  }

  // Create alert
  Future<int> createAlert(AlertModel alert) async {
    final db = await _dbHelper.database;
    return await db.insert('alerts', alert.toMap());
  }

  // Mark as read
  Future<void> markAsRead(int id) async {
    final db = await _dbHelper.database;
    await db.update('alerts', {'is_read': 1}, where: 'id = ?', whereArgs: [id]);
  }

  // Mark all as read
  Future<void> markAllAsRead() async {
    final db = await _dbHelper.database;
    await db.update('alerts', {'is_read': 1});
  }

  // Delete alert
  Future<void> deleteAlert(int id) async {
    final db = await _dbHelper.database;
    await db.delete('alerts', where: 'id = ?', whereArgs: [id]);
  }

  // Auto-generate alerts based on business rules
  Future<void> checkAndGenerateAlerts() async {
    // Check for low stock
    await _checkLowStock();

    // Check for pending readings
    await _checkPendingReadings();

    // Check for unsettled days
    await _checkUnsettledDays();

    // Check expiries
    await _checkExpiries();

    // Check pending cash
    await _checkPendingCash();

    // Check salary advances
    await _checkSalaryAdvance();
  }

  Future<void> _checkLowStock() async {
    final db = await _dbHelper.database;

    // Get tanks with stock below 20%
    final tanks = await db.rawQuery('''
      SELECT name, current_stock, capacity 
      FROM fuel_tanks 
      WHERE (current_stock * 1.0 / capacity) < 0.2
    ''');

    for (var tank in tanks) {
      final name = tank['name'] as String;
      final stock = tank['current_stock'] as double;
      final capacity = tank['capacity'] as double;
      final percent = ((stock / capacity) * 100).toStringAsFixed(1);

      // Check if alert already exists for this tank today
      final existing = await db.query(
        'alerts',
        where: 'type = ? AND message LIKE ? AND DATE(created_at) = DATE(?)',
        whereArgs: [
          AlertType.lowStock.name,
          '%$name%',
          DateTime.now().toIso8601String(),
        ],
      );

      if (existing.isEmpty) {
        await createAlert(
          AlertModel(
            type: AlertType.lowStock,
            title: 'Low Stock Alert',
            message: '$name tank is at $percent% capacity',
            severity: AlertSeverity.warning,
            createdAt: DateTime.now(),
          ),
        );
      }
    }
  }

  Future<void> _checkPendingReadings() async {
    final db = await _dbHelper.database;

    // Check if today's shift is open but no readings added
    final shifts = await db.query(
      'daily_shifts',
      where: 'DATE(date) = DATE(?) AND status = ?',
      whereArgs: [DateTime.now().toIso8601String(), 'Open'],
    );

    if (shifts.isNotEmpty) {
      final shiftId = shifts.first['id'] as int;

      // Check if any nozzle readings exist for this shift
      final readings = await db.query(
        'nozzle_readings',
        where: 'shift_id = ?',
        whereArgs: [shiftId],
      );

      if (readings.isEmpty) {
        // Check if alert already exists
        final existing = await db.query(
          'alerts',
          where: 'type = ? AND DATE(created_at) = DATE(?)',
          whereArgs: [
            AlertType.pendingReading.name,
            DateTime.now().toIso8601String(),
          ],
        );

        if (existing.isEmpty) {
          await createAlert(
            AlertModel(
              type: AlertType.pendingReading,
              title: 'Pending Nozzle Readings',
              message: 'No nozzle readings recorded for today\'s shift',
              severity: AlertSeverity.info,
              createdAt: DateTime.now(),
            ),
          );
        }
      }
    }
  }

  Future<void> _checkUnsettledDays() async {
    final db = await _dbHelper.database;

    // Find shifts that are Closed but not yet Settled (if you have such a status)
    // Or finds days where shift is closed but Day Settlement is not done.
    // Assuming 'Closed' means shift is done, but maybe 'Settled' is a separate flag?
    // For now, let's query shifts older than 2 days that are still 'Open'.

    final openShifts = await db.rawQuery('''
      SELECT date FROM daily_shifts 
      WHERE status = 'Open' AND date < date('now', '-1 day')
    ''');

    if (openShifts.isNotEmpty) {
      await _createUniqueAlert(
        type: AlertType.unsettledDay,
        title: 'Unsettled Shifts',
        message:
            'You have ${openShifts.length} past days with Open shifts. Please close them.',
        severity: AlertSeverity.warning,
      );
    }
  }

  Future<void> _checkExpiries() async {
    final db = await _dbHelper.database;
    final settings = await db.query('ro_settings');
    if (settings.isEmpty) return;

    final ro = settings.first;
    final now = DateTime.now();
    final warningDays = 30; // Alert 30 days prior

    final checks = {
      'Explosive License': ro['explosive_license_expiry'],
      'Fire Safety Certificate': ro['fire_safety_expiry'],
      'Legal Metrology Certificate': ro['legal_metrology_expiry'],
    };

    for (var entry in checks.entries) {
      if (entry.value != null) {
        final expiryDate = DateTime.parse(entry.value as String);
        final difference = expiryDate.difference(now).inDays;

        if (difference >= 0 && difference <= warningDays) {
          await _createUniqueAlert(
            type: AlertType.expiry,
            title: '${entry.key} Expiry',
            message:
                '${entry.key} expires in $difference days on ${expiryDate.toLocal().toIso8601String().split('T')[0]}',
            severity: difference < 7
                ? AlertSeverity.critical
                : AlertSeverity.warning,
          );
        } else if (difference < 0) {
          await _createUniqueAlert(
            type: AlertType.expiry,
            title: '${entry.key} EXPIRED',
            message:
                '${entry.key} expired on ${expiryDate.toLocal().toIso8601String().split('T')[0]}!',
            severity: AlertSeverity.critical,
          );
        }
      }
    }
  }

  Future<void> _checkPendingCash() async {
    final db = await _dbHelper.database;
    final employees = await db.query('employees', where: 'cash_balance > 0');

    for (var emp in employees) {
      final balance = emp['cash_balance'] as double;
      final name = emp['name'] as String;

      if (balance > 1000) {
        // Threshold for alert
        await _createUniqueAlert(
          type: AlertType.pendingReading, // Reusing pending type or create new
          title: 'Pending Cash: $name',
          message: '$name is holding ₹$balance cash.',
          severity: AlertSeverity.warning,
        );
      }
    }
  }

  Future<void> _checkSalaryAdvance() async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    // Assuming Salary Date is 1st of every month
    // Alert 3 days before -> 28th/29th/30th

    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    if (now.day >= daysInMonth - 3) {
      // Check for employees with outstanding advances
      // Simplified: Just querying employee_recoveries sum for now.
      // In a real app we'd aggregate Advance - Recovery.
      // For MVP, alerting broadly.

      // Let's assume we want to alert for ANY advance taken this month
      final thisMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}%';

      final advances = await db.rawQuery(
        '''
        SELECT e.name, SUM(er.amount) as total 
        FROM employee_recoveries er
        JOIN employees e ON er.employee_id = e.id
        WHERE er.type = 'Advance' AND er.shift_id IN (SELECT id FROM daily_shifts WHERE date LIKE ?)
        GROUP BY e.name
      ''',
        [thisMonth],
      );

      for (var adv in advances) {
        final total = adv['total'] as double;
        final name = adv['name'] as String;
        if (total > 0) {
          await _createUniqueAlert(
            type: AlertType.other,
            title: 'Salary Advance Settle',
            message:
                '$name has taken ₹$total advance this month. Please settle.',
            severity: AlertSeverity.info,
          );
        }
      }
    }
  }

  // Helper to prevent duplicate alerts
  Future<void> _createUniqueAlert({
    required AlertType type,
    required String title,
    required String message,
    required AlertSeverity severity,
  }) async {
    final db = await _dbHelper.database;
    final existing = await db.query(
      'alerts',
      where: 'type = ? AND title = ? AND DATE(created_at) = DATE(?)',
      whereArgs: [type.name, title, DateTime.now().toIso8601String()],
    );

    if (existing.isEmpty) {
      await createAlert(
        AlertModel(
          type: type,
          title: title,
          message: message,
          severity: severity,
          createdAt: DateTime.now(),
        ),
      );
    }
  }
}
