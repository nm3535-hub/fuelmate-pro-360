import '../../../../core/database/database_helper.dart';
import '../../../../data/models/daily_shift_model.dart';
import '../../../../data/models/nozzle_sale_model.dart';
import '../../../../data/models/credit_sale_model.dart';
import '../../../../data/models/expense_model.dart';
import '../../../../data/models/nozzle_reading_model.dart';

class DayBusinessRepository {
  final DatabaseHelper _dbHelper;

  DayBusinessRepository(this._dbHelper);

  // ================= ATTENDANCE / SHIFT =================
  Future<int> startShift(DailyShiftModel shift) async {
    return await _dbHelper.insert('daily_shifts', shift.toMap());
  }

  Future<DailyShiftModel?> getOpenShift() async {
    final List<Map<String, dynamic>> maps = await _dbHelper.query(
      'daily_shifts',
      where: "status = 'Open'",
      orderBy: "date DESC"
    );
    if (maps.isNotEmpty) {
      return DailyShiftModel.fromMap(maps.first);
    }
    return null;
  }

  Future<void> closeShift(int shiftId, int userId, double totalSale, double totalExpense) async {
    await _dbHelper.update(
      'daily_shifts',
      {
        'status': 'Locked',
        'closed_by': userId,
        'closed_at': DateTime.now().toIso8601String(),
        'total_sale_amount': totalSale,
        'total_expense_amount': totalExpense,
      },
      'id = ?',
      [shiftId],
    );
  }

  // ================= LAST SHIFT & CARRY FORWARD =================
  Future<DailyShiftModel?> getLastClosedShift() async {
    final List<Map<String, dynamic>> maps = await _dbHelper.query(
      'daily_shifts',
      where: "status = 'Locked'",
      orderBy: "closed_at DESC", 
      limit: 1
    );
    if (maps.isNotEmpty) return DailyShiftModel.fromMap(maps.first);
    return null;
  }

  Future<List<Map<String, dynamic>>> getNozzleReadings(int shiftId) async {
    return await _dbHelper.query('nozzle_readings', where: 'shift_id = ?', args: [shiftId]);
  }

  Future<void> initDayNozzleReadings(List<Map<String, dynamic>> readings) async {
      final db = await _dbHelper.database;
      await db.transaction((txn) async {
          for(var r in readings) {
              await txn.insert('nozzle_readings', r);
          }
      });
  }

  // ================= NOZZLE SALES =================
  Future<int> addNozzleSale(NozzleSaleModel sale) async {
    return await _dbHelper.insert('nozzle_sales', sale.toMap());
  }

  Future<List<NozzleSaleModel>> getSalesByShift(int shiftId) async {
    final List<Map<String, dynamic>> maps = await _dbHelper.query(
      'nozzle_sales', 
      where: 'shift_id = ?', 
      args: [shiftId]
    );
    return List.generate(maps.length, (i) => NozzleSaleModel.fromMap(maps[i]));
  }

   // ================= BULK SALES (Newly Added) =================
  Future<void> saveBulkSales({
    required List<NozzleSaleModel> sales,
    required List<NozzleReadingModel> readings,
    required Map<int, double> nextOpeningReadings, // nozzleId -> reading
  }) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
       // 1. Insert Sales
       for(var sale in sales) {
         if (sale.saleQty > 0) { // Only record non-zero sales? Or all? User said "Zero-sale nozzles can be handled".
           // Usually we record them even if 0 for history, but typically sales table is for SALES.
           // However, reading table is for readings.
           // Let's insert sale if qty > 0 OR if we want to track '0' sales.
           // Prompt implies "No separate page per nozzle", "Persist all".
           // Storing 0 sale is harmless.
           await txn.insert('nozzle_sales', sale.toMap());
         }
       }

       // 2. Insert/Update Readings
       for(var reading in readings) {
          // Check if exists for today/shift? Assuming new entries for simplicity or overwrite?
          // Usually insert.
          await txn.insert('nozzle_readings', reading.toMap());
       }

       // 3. Update Master Nozzle Readings
       for (var entry in nextOpeningReadings.entries) {
          await txn.rawUpdate(
             'UPDATE nozzles SET current_reading = ?, last_closing_reading = ? WHERE id = ?',
             [entry.value, entry.value, entry.key]
          );
       }
    });
  }

  // ================= CREDIT SALES =================
  Future<int> addCreditSale(CreditSaleModel sale) async {
    // Transactional: Add Sale -> Update Party Balance
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      int id = await txn.insert('credit_sales', sale.toMap());
      
      // Update Party Balance (Receivable increases)
      // We need to fetch current balance first or just do an atomic update
      // SQLite specific update:
      await txn.rawUpdate(
        'UPDATE parties SET current_balance = current_balance + ? WHERE id = ?',
        [sale.amount, sale.partyId]
      );
      
      return id;
    });
  }

  // ================= EXPENSES =================
  Future<int> addExpense(ExpenseModel expense) async {
    return await _dbHelper.insert('expenses', expense.toMap());
  }
  // ================= DASHBOARD STATS =================
  Future<Map<String, dynamic>> getTodayStats() async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}%";

    // 1. Total Fuel Sales Today
    // We look for shifts that started today.
    // Or we can query nozzle_sales joined with shifts? 
    // Simplified: Query nozzle_sales where shift_id IN (SELECT id FROM daily_shifts WHERE date LIKE today)
    
    // Total Sale Amount
    final saleResult = await db.rawQuery('''
      SELECT SUM(ns.rate * (ns.end_reading - ns.start_reading - ns.test_qty)) as total
      FROM nozzle_sales ns
      JOIN daily_shifts ds ON ns.shift_id = ds.id
      WHERE ds.date LIKE ?
    ''', [todayStr]);
    
    double totalFuelSale = (saleResult.first['total'] as num?)?.toDouble() ?? 0.0;

    // 2. Credit Sales Today
    final creditResult = await db.rawQuery('SELECT SUM(amount) as total FROM credit_sales WHERE date LIKE ?', [todayStr]);
    double totalCredit = (creditResult.first['total'] as num?)?.toDouble() ?? 0.0;

    // 3. Expenses Today
    final expenseResult = await db.rawQuery('SELECT SUM(amount) as total FROM expenses WHERE date LIKE ?', [todayStr]);
    double totalExpense = (expenseResult.first['total'] as num?)?.toDouble() ?? 0.0;

    // 4. Payment Modes (Approximation)
    // Fuel Sales - Credit Sales = Cash Sales (Simplified for MVP)
    // Digital payments would be tracked if we had a split. 
    // For now: 
    double cash = totalFuelSale - totalCredit; 
    if (cash < 0) cash = 0; // abnormal case

    return {
      'totalSale': totalFuelSale,
      'paymentMode': {
        'Cash': cash,
        'Credit': totalCredit, // This matches Fuel Credit + Direct Credit? Let's assume Credit Sales are part of Fuel Sales for now or separate?
        // Usually Credit Sales are entered separately or marked on fuel.
        // If nozzle_sales tracks total volume, and credit_sales tracks the credit part.
        'Expense': totalExpense,
      }
    };
  }

  Future<List<double>> getLast30DaysSales() async {
    final db = await _dbHelper.database;
    // Get last 30 days
    final List<double> sales = [];
    final now = DateTime.now();
    
    for (int i = 29; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      final dateStr = "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}%";
      
      final res = await db.rawQuery('''
        SELECT SUM(total_sale_amount) as total 
        FROM daily_shifts 
        WHERE date LIKE ?
      ''', [dateStr]);
      
      sales.add((res.first['total'] as num?)?.toDouble() ?? 0.0);
    }
    return sales;
  }
}
