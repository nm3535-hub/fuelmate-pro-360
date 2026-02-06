import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../data/models/credit_sale_model.dart';
import '../../../../data/models/invoice_model.dart';

final invoiceRepositoryProvider = Provider((ref) => InvoiceRepository(DatabaseHelper()));

class InvoiceRepository {
  final DatabaseHelper _dbHelper;

  InvoiceRepository(this._dbHelper);

  // --- Invoice Generation ---

  /// Creates a Consolidated Invoice for selected Credit Sales.
  /// This transaction:
  /// 1. Creates the Invoice header.
  /// 2. Creates Invoice Items (line items).
  /// 3. Updates the linked Credit Sales (sets is_invoiced = 1, invoice_id = NEW_ID).
  Future<int> createConsolidatedInvoice({
    required InvoiceModel invoice,
    required List<CreditSaleModel> sales,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      // 1. Insert Invoice Header
      final invoiceId = await txn.insert('invoices', invoice.toMap());

      // 2. Insert Items
      for (var item in invoice.items) {
        // Create a copy with the new invoiceId
        final itemMap = item.toMap();
        itemMap['invoice_id'] = invoiceId;
        itemMap.remove('id'); // Ensure auto-increment
        await txn.insert('invoice_items', itemMap);
      }

      // 3. Update Sales
      for (var sale in sales) {
        await txn.update(
          'credit_sales',
          {
            'is_invoiced': 1,
            'invoice_id': invoiceId,
          },
          where: 'id = ?',
          whereArgs: [sale.id],
        );
      }
      
      return invoiceId;
    });
  }

  /// Creates a Direct Invoice (Instant).
  /// If this invoice is for a Party, you might also want to record a Credit Sale in the background
  /// to maintain the ledger, but mark it as immediately invoiced.
  Future<int> createDirectInvoice(InvoiceModel invoice) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      // 1. Insert Invoice
      final invoiceId = await txn.insert('invoices', invoice.toMap());

      // 2. Items
      for (var item in invoice.items) {
        final itemMap = item.toMap();
        itemMap['invoice_id'] = invoiceId;
        itemMap.remove('id');
        await txn.insert('invoice_items', itemMap);
      }
      
      // If we need to allow "Direct" invoices to show up in ledger, we'd add logic here
      // But typically Direct Invoice IS the bill. 
      // User prompt: "Sale is immediately marked invoiced=true".
      
      return invoiceId;
    });
  }

  // --- Fetching ---

  Future<List<CreditSaleModel>> getUninvoicedSales({
    required int partyId,
    DateTimeRange? dateRange,
  }) async {
    final db = await _dbHelper.database;
    
    String where = 'party_id = ? AND is_invoiced = 0';
    List<dynamic> args = [partyId];

    // Note: credit_sales doesn't have a direct 'date' column? 
    // It links to 'daily_shifts' -> 'date'.
    // We need a JOIN to filter by date efficiently.
    
    final query = '''
      SELECT cs.* 
      FROM credit_sales cs
      JOIN daily_shifts ds ON cs.shift_id = ds.id
      WHERE cs.party_id = ? AND cs.is_invoiced = 0
      ${dateRange != null ? "AND ds.date BETWEEN ? AND ?" : ""}
      ORDER BY ds.date ASC
    ''';
    
    if (dateRange != null) {
      args.add(dateRange.start.toIso8601String());
      args.add(dateRange.end.toIso8601String());
    }

    final List<Map<String, dynamic>> maps = await db.rawQuery(query, args);
    return List.generate(maps.length, (i) => CreditSaleModel.fromMap(maps[i]));
  }
  
  Future<String> getNextInvoiceNumber() async {
     // Simple auto-increment logic for MVP: "INV-{YEAR}-{ID}"
     // We define a logic or fetch last.
     final db = await _dbHelper.database;
     final res = await db.rawQuery('SELECT MAX(id) as maxId FROM invoices');
     int nextId = (res.first['maxId'] as int? ?? 0) + 1;
     return "INV-${DateTime.now().year}-$nextId";
  }
}
