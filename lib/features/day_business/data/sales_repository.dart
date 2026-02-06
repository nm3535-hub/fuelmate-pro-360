import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../data/models/shift_model.dart';
import '../../../../data/models/nozzle_model.dart';
import '../../../../data/models/product_model.dart';
import 'package:sqflite_common/sqlite_api.dart';

int _firstIntValue(List<Map<String, Object?>> result) {
  if (result.isEmpty || result.first.values.isEmpty) return 0;
  final value = result.first.values.first;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

// --- DATA TRANSFER OBJECTS ---

class FuelSaleDTO {
  final int? id; // Null for new, present for update
  final int shiftId;
  final int nozzleId;
  final int productId;
  final int employeeId;
  final double startReading;
  final double endReading;
  final double testQty;
  final double rate;
  final String? createdAt;
  final String? editedAt;
  final int? editedBy;

  FuelSaleDTO({
    this.id,
    required this.shiftId,
    required this.nozzleId,
    required this.productId,
    required this.employeeId,
    required this.startReading,
    required this.endReading,
    required this.testQty,
    required this.rate,
    this.createdAt,
    this.editedAt,
    this.editedBy,
  });

  Map<String, dynamic> toMap() {
    final Map<String, Object?> map = {
      'shift_id': shiftId,
      'nozzle_id': nozzleId,
      'product_id': productId,
      'employee_id': employeeId,
      'start_reading': startReading,
      'end_reading': endReading,
      'test_qty': testQty,
      'rate': rate,
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
    };
    if (id != null) map['id'] = id;
    if (editedAt != null) map['edited_at'] = editedAt;
    if (editedBy != null) map['edited_by'] = editedBy;
    return map;
  }
  
  static FuelSaleDTO fromMap(Map<String, dynamic> map) {
    return FuelSaleDTO(
      id: map['id'],
      shiftId: map['shift_id'],
      nozzleId: map['nozzle_id'],
      productId: map['product_id'],
      employeeId: map['employee_id'],
      startReading: map['start_reading'],
      endReading: map['end_reading'],
      testQty: map['test_qty'] ?? 0,
      rate: map['rate'],
      createdAt: map['created_at'],
      editedAt: map['edited_at'],
      editedBy: map['edited_by'],
    );
  }
}

class LubeSaleDTO {
  final int shiftId;
  final int productId;
  final int employeeId;
  final double qty;
  final double rate;

  LubeSaleDTO({
    required this.shiftId,
    required this.productId,
    required this.employeeId,
    required this.qty,
    required this.rate,
  });

   Map<String, dynamic> toMap() {
    return {
      'shift_id': shiftId,
      'product_id': productId,
      'employee_id': employeeId,
      'qty': qty,
      'rate': rate,
    };
  }
}

class StockEntryDTO {
  final String date;
  final int? vendorId;
  final int productId;
  final String type;
  final double quantity;
  final double rate;
  final double amount;
  final String invoiceNo;
  final String description;

  StockEntryDTO({
    required this.date,
    this.vendorId,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.rate,
    required this.amount,
    required this.invoiceNo,
    required this.description,
  });
  
  Map<String, dynamic> toMap() {
    return {
      'date': date,
      'vendor_id': vendorId,
      'product_id': productId,
      'type': type,
      'quantity': quantity,
      'rate': rate,
      'amount': amount,
      'invoice_no': invoiceNo,
      'description': description,
    };
  }
}

// --- REPOSITORY ---

final salesRepositoryProvider = Provider((ref) => SalesRepository(DatabaseHelper()));

class SalesRepository {
  final DatabaseHelper _dbHelper;

  SalesRepository(this._dbHelper);

  // --- DAILY PRICE MANDATE ---
  
  // A. Check if price exists for date
  Future<bool> checkDailyPriceExists(String date) async {
    final db = await _dbHelper.database;
    // We check if ANY fuel product has a price for this date.
    // Ideally we should check if ALL active fuel products have it, but for MVP blocking, even one entry suggests update done.
    // Better: Count Active Fuel Products vs Count Prices.
    
    // 1. Count Active Fuel Products
    final resultProd = await db.rawQuery("SELECT COUNT(*) as c FROM products WHERE type IN ('Fuel', 'CNG') AND is_active = 1");
    int fuelCount = _firstIntValue(resultProd);
    
    if (fuelCount == 0) return true; // No fuel products, so no block needed.

    // 2. Count Prices for Date
    final resultPrice = await db.rawQuery("SELECT COUNT(*) as c FROM product_prices WHERE date = ?", [date]);
    int priceCount = _firstIntValue(resultPrice);
    
    // User requirement: "Today's price exists for ALL saleable products"
    return priceCount >= fuelCount;
  }
  
  // B. Get Daily Price
  Future<double?> getDailyPrice(int productId, String date) async {
    final db = await _dbHelper.database;
    final res = await db.query(
      'product_prices',
      columns: ['price'],
      where: 'product_id = ? AND date = ?',
      whereArgs: [productId, date]
    );
    if (res.isNotEmpty) return res.first['price'] as double;
    return null;
  }
  
  // C. Save Daily Prices
  Future<void> saveDailyPrices(List<Map<String, dynamic>> prices) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      for (var p in prices) {
        await txn.insert(
          'product_prices',
          p,
          conflictAlgorithm: ConflictAlgorithm.replace // Update if exists
        );
        
        // OPTIONAL: Update Product Master Current Price too for reference/fallback?
        // User said: "Product Master price is NEVER used for sales".
        // BUT for display elsewhere, might be good.
        // Let's keep master in sync just in case, but Sale Widget will use strict getDailyPrice.
        await txn.update(
          'products',
          {'current_price': p['price']},
          where: 'id = ?',
          whereArgs: [p['product_id']]
        );
      }
    });
  }

  // 1. Shift Validation
  Future<ShiftModel?> getOpenShift() async {
    final db = await _dbHelper.database;
    final res = await db.query(
      'daily_shifts',
      where: 'status = ?',
      whereArgs: ['Open'],
      orderBy: 'id DESC',
      limit: 1,
    );
    if (res.isNotEmpty) return ShiftModel.fromMap(res.first);
    return null;
  }

  // 2. Fetch Nozzles with Product Details
  Future<List<NozzleModel>> getActiveNozzles() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('nozzles', where: 'is_active = 1');
    return List.generate(maps.length, (i) => NozzleModel.fromMap(maps[i]));
  }

  // 2.1 Fetch Existing Sales for Shift (Strict Mode)
  Future<List<FuelSaleDTO>> getSalesForShift(int shiftId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'nozzle_sales',
      where: 'shift_id = ?',
      whereArgs: [shiftId],
    );
    return List.generate(maps.length, (i) => FuelSaleDTO.fromMap(maps[i]));
  }

  // 2.2 Fetch Filtered Sales (History)
  Future<List<FuelSaleDTO>> getFilteredSales({
    required String startDate,
    required String endDate,
    int? shiftId,
    int? productId,
    List<int>? employeeIds, 
  }) async {
    final db = await _dbHelper.database;
    String sql = '''
      SELECT ns.* 
      FROM nozzle_sales ns
      JOIN daily_shifts ds ON ns.shift_id = ds.id
      WHERE ds.date BETWEEN ? AND ?
    ''';
    List<dynamic> args = [startDate, endDate];
    if (shiftId != null) {
      sql += ' AND ns.shift_id = ?';
      args.add(shiftId);
    }
    if (productId != null) {
      sql += ' AND ns.product_id = ?';
      args.add(productId);
    }
    if (employeeIds != null && employeeIds.isNotEmpty) {
      final placeholders = List.filled(employeeIds.length, '?').join(',');
      sql += ' AND ns.employee_id IN ($placeholders)';
      args.addAll(employeeIds);
    }
    sql += ' ORDER BY ns.created_at DESC';
    final List<Map<String, dynamic>> maps = await db.rawQuery(sql, args);
    return List.generate(maps.length, (i) => FuelSaleDTO.fromMap(maps[i]));
  }

  // 3. Save Fuel Sale (Single) - KEPT FOR COMPATIBILITY
  Future<void> saveFuelSale(FuelSaleDTO sale) async {
    await saveBatchFuelSales([sale]);
  }

  // 3.1 Batch Save Fuel Sales (Initial Entry)
  Future<void> saveBatchFuelSales(List<FuelSaleDTO> sales) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      for (final sale in sales) {
        // A. Insert Sale Record
        await txn.insert('nozzle_sales', sale.toMap());
        
        // B. Update Nozzle Closing Reading
        await txn.update(
          'nozzles',
          {'last_closing_reading': sale.endReading},
          where: 'id = ?',
          whereArgs: [sale.nozzleId],
        );

        // C. Deduct Stock
        await _updateTankStock(txn, sale.nozzleId, (sale.endReading - sale.startReading) - sale.testQty, deduct: true);
      }
    });
  }

  // 3.2 Update Fuel Sale (Edit with Stock Reversal)
  Future<void> updateFuelSale(FuelSaleDTO sale) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      // 1. Get Old Sale
      final oldRes = await txn.query('nozzle_sales', where: 'id = ?', whereArgs: [sale.id]);
      if (oldRes.isEmpty) throw Exception("Original sale not found for update");
      final oldSale = FuelSaleDTO.fromMap(oldRes.first);

      // 2. Revert Old Stock (Refund)
      final oldQty = (oldSale.endReading - oldSale.startReading) - oldSale.testQty;
      await _updateTankStock(txn, oldSale.nozzleId, oldQty, deduct: false); // Add back

      // 3. Update Sale Record
      await txn.update(
        'nozzle_sales',
        {
           'end_reading': sale.endReading,
           'test_qty': sale.testQty,
           'employee_id': sale.employeeId,
           'edited_at': DateTime.now().toIso8601String(),
           'edited_by': 1, // Assume Admin/User ID 1 for now, pass actual user later
           // 'previous_readings': jsonEncode(oldSale.toMap()) // Could store full history here
        },
        where: 'id = ?',
        whereArgs: [sale.id],
      );

      // 4. Update Nozzle Closing
      await txn.update(
        'nozzles',
        {'last_closing_reading': sale.endReading},
        where: 'id = ?',
        whereArgs: [sale.nozzleId],
      );

      // 5. Deduct New Stock
      final newQty = (sale.endReading - sale.startReading) - sale.testQty;
      await _updateTankStock(txn, sale.nozzleId, newQty, deduct: true);
    });
  }

  // Helper for stock calculation
  Future<void> _updateTankStock(var txn, int nozzleId, double qty, {required bool deduct}) async {
    final List<Map<String, dynamic>> mapRes = await txn.query(
      'nozzle_tank_mapping',
      where: 'nozzle_id = ? AND is_active = 1',
      limit: 1
    );
    
    int? tankId;
    if (mapRes.isNotEmpty) {
      tankId = mapRes.first['tank_id'];
    } else {
      final nozzleRes = await txn.query('nozzles', columns: ['tank_id'], where: 'id = ?', whereArgs: [nozzleId]);
      if (nozzleRes.isNotEmpty) tankId = nozzleRes.first['tank_id'] as int?; 
    }

    if (tankId != null) {
      if (deduct) {
        await txn.rawUpdate('UPDATE tanks SET current_stock = current_stock - ? WHERE id = ?', [qty, tankId]);
      } else {
        await txn.rawUpdate('UPDATE tanks SET current_stock = current_stock + ? WHERE id = ?', [qty, tankId]);
      }
    }
  }
  
  // 4. Save Lube Sale
  Future<void> saveLubeSale(LubeSaleDTO sale) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.insert('counter_sales', sale.toMap());
      await txn.rawUpdate(
        'UPDATE products SET current_stock = current_stock - ? WHERE id = ?',
        [sale.qty, sale.productId]
      );
    });
  }

  // 5. Save Stock Entry (Purchase)
  Future<void> saveStockEntry(StockEntryDTO entry) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.insert('purchases', entry.toMap());
      if (entry.type == 'Fuel' || entry.type == 'CNG') {
        final tanks = await txn.query('tanks', where: 'product_id = ?', whereArgs: [entry.productId]);
        if (tanks.isNotEmpty) {
           final tankId = tanks.first['id'];
           await txn.rawUpdate(
             'UPDATE tanks SET current_stock = current_stock + ? WHERE id = ?',
             [entry.quantity, tankId]
           );
        }
      } else {
        await txn.rawUpdate(
          'UPDATE products SET current_stock = current_stock + ? WHERE id = ?',
          [entry.quantity, entry.productId]
        );
      }
    });
  }
}
