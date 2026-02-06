import '../../core/database/database_helper.dart';
import '../../data/models/purchase_model.dart';
import '../../data/models/invoice_model.dart'; // New Import

class FinancialRepository {
  final DatabaseHelper _db;

  FinancialRepository(this._db);

  // --- Purchase ---
  Future<int> addPurchase(PurchaseModel purchase) async {
    final db = await _db.database;
    // 1. Insert Purchase
    final id = await db.insert('purchases', purchase.toMap());

    // 2. Logic: If Fuel/Lube, update Tank Stock or Product Inventory?
    // For Fuel: Increase Tank Stock? But which tank? 
    // Usually Purchase -> Product -> distributed to tanks.
    // For simplicity V2: We just track purchase. Stock Logic handles (Opening + Purchase - Sale).
    // So we don't auto-update Tank capacity here, but calculation logic must use this table.
    
    return id;
  }

  Future<List<PurchaseModel>> getPurchases() async {
    final db = await _db.database;
    final res = await db.query('purchases', orderBy: 'date DESC');
    return res.map((e) => PurchaseModel.fromMap(e)).toList();
  }

  // --- Billing ---
  Future<int> addInvoice(InvoiceModel invoice) async {
    final db = await _db.database;
    return await db.insert('invoices', invoice.toMap());
  }

  Future<List<InvoiceModel>> getInvoices() async {
    final db = await _db.database;
    final res = await db.query('invoices', orderBy: 'date DESC');
    return res.map((e) => InvoiceModel.fromMap(e)).toList();
  }
}
