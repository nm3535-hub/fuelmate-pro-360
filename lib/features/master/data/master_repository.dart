import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../data/models/product_model.dart';
import '../../../../data/models/party_model.dart';
import '../../../../data/models/fuel_tank_model.dart';
import '../../../../data/models/nozzle_model.dart';
import '../../../../data/models/employee_model.dart';
import '../../../data/models/mpd_model.dart';

class MasterRepository {
  final DatabaseHelper _dbHelper;

  MasterRepository(this._dbHelper);

  // ================= MPDs =================
  Future<List<MpdModel>> getMpds() async {
    final List<Map<String, dynamic>> maps = await _dbHelper.query('mpds');
    return List.generate(maps.length, (i) => MpdModel.fromMap(maps[i]));
  }

  Future<int> addMpd(MpdModel mpd) async {
    return await _dbHelper.insert('mpds', mpd.toMap());
  }

  Future<void> disableMpd(int mpdId) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      // 1. Disable MPD
      await txn.update(
        'mpds',
        {'is_active': 0},
        where: 'id = ?',
        whereArgs: [mpdId],
      );
      
      // 2. Disable Linked Nozzles
      await txn.update(
        'nozzles',
        {'is_active': 0},
        where: 'mpd_id = ?',
        whereArgs: [mpdId],
      );
    });
  }

  // ================= PRODUCTS =================
  Future<int> addProduct(ProductModel product) async {
    return await _dbHelper.insert('products', product.toMap());
  }

  Future<List<ProductModel>> getProducts() async {
    final List<Map<String, dynamic>> maps = await _dbHelper.query('products', where: 'is_active = ?', args: [1]);
    return List.generate(maps.length, (i) => ProductModel.fromMap(maps[i]));
  }

  Future<int> updateProduct(ProductModel product) async {
    return await _dbHelper.update('products', product.toMap(), 'id = ?', [product.id]);
  }
  
  // ================= TANKS =================
  Future<int> addTank(FuelTankModel tank) async {
    return await _dbHelper.insert('tanks', tank.toMap());
  }

  Future<List<FuelTankModel>> getTanks() async {
    final List<Map<String, dynamic>> maps = await _dbHelper.query('tanks');
    return List.generate(maps.length, (i) => FuelTankModel.fromMap(maps[i]));
  }
  
  // ================= NOZZLES =================
  Future<int> addNozzle(NozzleModel nozzle) async {
    return await _dbHelper.insert('nozzles', nozzle.toMap());
  }

  Future<List<NozzleModel>> getAllNozzles() async {
    final List<Map<String, dynamic>> maps = await _dbHelper.query('nozzles');
    return List.generate(maps.length, (i) => NozzleModel.fromMap(maps[i]));
  }

  Future<List<NozzleModel>> getNozzlesByStatus(bool isActive) async {
    final List<Map<String, dynamic>> maps = await _dbHelper.query(
      'nozzles', 
      where: 'is_active = ?', 
      args: [isActive ? 1 : 0]
    );
    return List.generate(maps.length, (i) => NozzleModel.fromMap(maps[i]));
  }

  Future<void> updateNozzleReadings(int nozzleId, double currentReading, double lastClosingReading) async {
    await _dbHelper.update(
      'nozzles',
      {
        'current_reading': currentReading,
        'last_closing_reading': lastClosingReading,
      },
      'id = ?',
      [nozzleId],
    );
  }

  // --- MAPPING LOGIC ---
  Future<void> assignNozzleToTank(int nozzleId, int tankId) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      // 1. Deactivate old mappings for this nozzle
      await txn.update(
        'nozzle_tank_mapping',
        {'is_active': 0, 'unassigned_at': DateTime.now().toIso8601String()},
        where: 'nozzle_id = ? AND is_active = 1',
        whereArgs: [nozzleId],
      );

      // 2. Insert new mapping
      await txn.insert('nozzle_tank_mapping', {
        'nozzle_id': nozzleId,
        'tank_id': tankId,
        'is_active': 1,
        'assigned_at': DateTime.now().toIso8601String(),
      });
      
      // 3. Update legacy tank_id column (Optional, for backward compat if needed)
      await txn.update('nozzles', {'tank_id': tankId}, where: 'id = ?', whereArgs: [nozzleId]);
    });
  }

  Future<List<Map<String, dynamic>>> getActiveNozzleMappings() async {
     return await _dbHelper.query('nozzle_tank_mapping', where: 'is_active = 1');
  }
  
  
  // ================= EMPLOYEES =================
  Future<int> addEmployee(EmployeeModel employee) async {
    return await _dbHelper.insert('employees', employee.toMap());
  }

  Future<List<EmployeeModel>> getEmployees({String? role}) async {
    String where = 'is_active = 1';
    List<dynamic> args = [];
    
    if (role != null) {
      where += ' AND role = ?';
      args.add(role);
    }
    
    // Manual Query since database_helper query helper takes optional args differently
    // Actually, helper usage: query(table, where: , args: )
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('employees', where: where, whereArgs: args.isEmpty ? null : args);
    return List.generate(maps.length, (i) => EmployeeModel.fromMap(maps[i]));
  }

  // ================= PARTIES =================
  Future<int> addParty(PartyModel party) async {
    return await _dbHelper.insert('parties', party.toMap());
  }

  Future<List<PartyModel>> getParties() async {
    final List<Map<String, dynamic>> maps = await _dbHelper.query('parties', where: 'is_active = ?', args: [1]);
    return List.generate(maps.length, (i) => PartyModel.fromMap(maps[i]));
  }
  
  // ================= HELPERS for SALES =================
  Future<ProductModel?> getProductById(int id) async {
    final List<Map<String, dynamic>> maps = await _dbHelper.query('products', where: 'id = ?', args: [id]);
    if (maps.isNotEmpty) return ProductModel.fromMap(maps.first);
    return null;
  }
}

final masterRepositoryProvider = Provider((ref) => MasterRepository(DatabaseHelper()));
