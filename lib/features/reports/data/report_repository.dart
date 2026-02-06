import '../../../../core/database/database_helper.dart';

class ReportRepository {
  final DatabaseHelper _dbHelper;

  ReportRepository(this._dbHelper);

  Future<Map<String, dynamic>> getDailyShiftReport(int shiftId) async {
    final db = await _dbHelper.database;
    
    // 1. Shift Info
    final shift = (await db.query('daily_shifts', where: 'id = ?', whereArgs: [shiftId])).first;
    
    // 2. Sales (Grouped by Product Type)
    // We join nozzle_sales -> products to group by type
    final salesResult = await db.rawQuery('''
      SELECT p.type, SUM(ns.amount) as total_amount, SUM(sale_qty) as total_qty 
      FROM nozzle_sales ns
      JOIN products p ON ns.product_id = p.id
      WHERE ns.shift_id = ?
      GROUP BY p.type
    ''', [shiftId]);
    
    // 3. Credit Sales
    final creditResult = await db.rawQuery('''
      SELECT SUM(amount) as total_credit
      FROM credit_sales
      WHERE shift_id = ?
    ''', [shiftId]);
    
    // 4. Expenses
    final expenseResult = await db.rawQuery('''
      SELECT category, SUM(amount) as total_expense
      FROM expenses
      WHERE shift_id = ?
      GROUP BY category
    ''', [shiftId]);

    // 5. Total Collection (Cash + Digital + Verified Credit?)
    // Actually, Collections = (Total Sales) - (Credit Sales) - (Expenses)? 
    // Or we track Collections separately if we had a 'receipts' table.
    // For now: Net Cash = (Fuel Sales + Other Sales) - Credit Sales - Expenses.
    
    double totalFuelSale = 0.0;
    double totalCredit = (creditResult.first['total_credit'] as num?)?.toDouble() ?? 0.0;
    double totalExpense = 0.0;
    
    for (var row in salesResult) {
      totalFuelSale += (row['total_amount'] as num?)?.toDouble() ?? 0.0;
    }
    
    for (var row in expenseResult) {
      totalExpense += (row['total_expense'] as num?)?.toDouble() ?? 0.0;
    }
    
    double netCash = totalFuelSale - totalCredit - totalExpense;

    return {
      'shift': shift,
      'sales_by_type': salesResult,
      'total_sales': totalFuelSale,
      'total_credit': totalCredit,
      'expenses': expenseResult,
      'total_expense': totalExpense,
      'net_cash': netCash,
    };
  }
}
