import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import '../../data/models/daily_sale_model.dart';
import '../../data/models/fuel_tank_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<String> get dbPath async {
    final appDocDir = await getApplicationDocumentsDirectory();
    return join(appDocDir.path, 'fuelmate_pro_v2.db'); // V2 Database File
  }

  Future<Database> _initDatabase() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    
    final path = await dbPath;

    final db = await openDatabase(
      path,
      version: 16, // Bumped for Daily Price Mandate
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: (db) async {
         await db.execute('PRAGMA foreign_keys = ON');
      }
    );
    
    // Ensure Admin User Exists (Fix for missing initial seed)
    await _checkAndSeedAdmin(db);
    
    return db;
  }

   Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      // Add RO settings table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS ro_settings(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          ro_name TEXT NOT NULL,
          company_name TEXT,
          sap_code TEXT,
          gst_number TEXT,
          address TEXT,
          city TEXT,
          state TEXT,
          pincode TEXT,
          location TEXT,
          phone TEXT,
          email TEXT,
          updated_at TEXT
        )
      ''');
      
      // Insert default RO settings
      await db.insert('ro_settings', {
        'ro_name': 'My Petrol Pump',
        'updated_at': DateTime.now().toIso8601String(),
      });
    }
    
    if (oldVersion < 4) {
      // Add new fields to ro_settings
      await db.execute('ALTER TABLE ro_settings ADD COLUMN latitude REAL');
      await db.execute('ALTER TABLE ro_settings ADD COLUMN longitude REAL');
      await db.execute('ALTER TABLE ro_settings ADD COLUMN oil_company TEXT');
      
      // Add new fields to nozzles
      await db.execute('ALTER TABLE nozzles ADD COLUMN last_closing_reading REAL DEFAULT 0');
      await db.execute('ALTER TABLE nozzles ADD COLUMN is_opening_locked INTEGER DEFAULT 1');
      
      // Create alerts table
      await db.execute('''
        CREATE TABLE alerts(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          type TEXT NOT NULL,
          title TEXT NOT NULL,
          message TEXT NOT NULL,
          severity TEXT NOT NULL,
          created_at TEXT NOT NULL,
          is_read INTEGER DEFAULT 0
        )
      ''');
      
      // Create working_notes table
      await db.execute('''
        CREATE TABLE working_notes(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          date TEXT NOT NULL,
          content TEXT NOT NULL,
          created_by INTEGER NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
      
      // Create nozzle_readings table
      await db.execute('''
        CREATE TABLE nozzle_readings(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nozzle_id INTEGER NOT NULL,
          date TEXT NOT NULL,
          shift_id INTEGER NOT NULL,
          opening_reading REAL NOT NULL,
          closing_reading REAL NOT NULL,
          test_qty REAL DEFAULT 0,
          is_opening_manual INTEGER DEFAULT 0,
          manual_opening_reason TEXT,
          approved_by INTEGER,
          FOREIGN KEY (nozzle_id) REFERENCES nozzles(id),
          FOREIGN KEY (shift_id) REFERENCES daily_shifts(id)
        )
      ''');
    }
    
    if (oldVersion < 5) {
      // Add is_active to nozzles
      await db.execute('ALTER TABLE nozzles ADD COLUMN is_active INTEGER DEFAULT 1');
    }

    if (oldVersion < 6) {
      // Notification Support
      await db.execute('ALTER TABLE ro_settings ADD COLUMN explosive_license_expiry TEXT');
      await db.execute('ALTER TABLE ro_settings ADD COLUMN fire_safety_expiry TEXT');
      await db.execute('ALTER TABLE ro_settings ADD COLUMN legal_metrology_expiry TEXT');
      
      // Cash Tracking
      await db.execute('ALTER TABLE employees ADD COLUMN cash_balance REAL DEFAULT 0');
    }

    if (oldVersion < 7) {
      // Invoicing Module
      
      // Update Invoices Table
      await db.execute('ALTER TABLE invoices ADD COLUMN sub_total REAL DEFAULT 0');
      await db.execute('ALTER TABLE invoices ADD COLUMN total_tax REAL DEFAULT 0');
      await db.execute('ALTER TABLE invoices ADD COLUMN round_off REAL DEFAULT 0');
      await db.execute('ALTER TABLE invoices ADD COLUMN vehicle_no TEXT');
      await db.execute('ALTER TABLE invoices ADD COLUMN other_ref TEXT');
      
      // Create Invoice Items Table
      await db.execute('''
        CREATE TABLE invoice_items(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          invoice_id INTEGER NOT NULL,
          product_id INTEGER, -- Optional (might be custom item)
          description TEXT NOT NULL,
          hsn_code TEXT,
          qty REAL NOT NULL,
          rate REAL NOT NULL,
          tax_percent REAL NOT NULL, -- 0, 5, 12, 18, 28
          tax_type TEXT NOT NULL, -- GST, VAT, None
          tax_amount REAL NOT NULL,
          total_amount REAL NOT NULL,
          FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE
        )
      ''');
    }

    if (oldVersion < 8) {
      // RO Profile V2 Update
      await db.execute('ALTER TABLE ro_settings ADD COLUMN country TEXT DEFAULT "India"');
      await db.execute('ALTER TABLE ro_settings ADD COLUMN tax_type TEXT DEFAULT "GST"');
      await db.execute('ALTER TABLE ro_settings ADD COLUMN vat_number TEXT');
      await db.execute('ALTER TABLE ro_settings ADD COLUMN explosive_license_number TEXT');
    }
    if (oldVersion < 9) {
      // Fix: Update admin password to hash
      // Hash of 'admin123'
      final bytes = utf8.encode('admin123');
      final hash = sha256.convert(bytes).toString();
      
      await db.update(
        'users', 
        {'password_hash': hash},
        where: "username = ? AND password_hash = ?",
        whereArgs: ['admin', 'admin123']
      );
    }
    
    if (oldVersion < 10) {
      // Add product_id to nozzles for direct linking
      try {
        await db.execute('ALTER TABLE nozzles ADD COLUMN product_id INTEGER DEFAULT 0');
      } catch (e) {
        // Column might exist
      }
    }

    if (oldVersion < 11) {
      // Major Refactor: Nozzle-Tank Decoupling
      
      // PRE-MIGRATION REPAIR: Ensure source table has all expected columns
      // This handles cases where previous migrations (v4, v5) might have failed or been inconsistent
      try { await db.execute('ALTER TABLE nozzles ADD COLUMN is_active INTEGER DEFAULT 1'); } catch (_) {}
      try { await db.execute('ALTER TABLE nozzles ADD COLUMN last_closing_reading REAL DEFAULT 0'); } catch (_) {}
      try { await db.execute('ALTER TABLE nozzles ADD COLUMN is_opening_locked INTEGER DEFAULT 1'); } catch (_) {}
      try { await db.execute('ALTER TABLE nozzles ADD COLUMN product_id INTEGER DEFAULT 0'); } catch (_) {}
      
      // 1. Create Mapping Table
      await db.execute('''
        CREATE TABLE nozzle_tank_mapping(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nozzle_id INTEGER NOT NULL,
          tank_id INTEGER NOT NULL,
          is_active INTEGER DEFAULT 1,
          assigned_at TEXT NOT NULL,
          unassigned_at TEXT,
          FOREIGN KEY (nozzle_id) REFERENCES nozzles(id),
          FOREIGN KEY (tank_id) REFERENCES tanks(id)
        )
      ''');

      // 2. Migrate existing Nozzle-Tank links to Mapping Table
      // (Assuming all current nozzles have a tank_id)
      final List<Map<String, dynamic>> existing = await db.query('nozzles');
      for (var row in existing) {
        if (row['tank_id'] != null && row['tank_id'] != 0) {
          await db.insert('nozzle_tank_mapping', {
            'nozzle_id': row['id'],
            'tank_id': row['tank_id'],
            'is_active': 1,
            'assigned_at': DateTime.now().toIso8601String()
          });
        }
      }

      // 3. Make tank_id NULLABLE in nozzles table (requires recreation)
      await db.execute('PRAGMA foreign_keys=OFF');
      
      await db.execute('''
        CREATE TABLE nozzles_new(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          mpd_id INTEGER NOT NULL,
          tank_id INTEGER, -- Nullable
          product_id INTEGER NOT NULL,
          current_reading REAL NOT NULL,
          last_closing_reading REAL DEFAULT 0,
          is_opening_locked INTEGER DEFAULT 1,
          is_active INTEGER DEFAULT 1,
          FOREIGN KEY (mpd_id) REFERENCES mpds (id),
          FOREIGN KEY (tank_id) REFERENCES tanks (id),
          FOREIGN KEY (product_id) REFERENCES products (id)
        )
      ''');

      // Copy data
      await db.execute('''
        INSERT INTO nozzles_new (id, name, mpd_id, tank_id, product_id, current_reading, last_closing_reading, is_opening_locked, is_active)
        SELECT id, name, mpd_id, tank_id, product_id, current_reading, last_closing_reading, is_opening_locked, is_active FROM nozzles
      ''');

      await db.execute('DROP TABLE nozzles');
      await db.execute('ALTER TABLE nozzles_new RENAME TO nozzles');
      
      await db.execute('PRAGMA foreign_keys=ON');
      await db.execute('PRAGMA foreign_keys=ON');
    }

    if (oldVersion < 12) {
      // Dual Invoicing Support
      
      // 1. Update Credit Sales to track invoicing status
      try { await db.execute('ALTER TABLE credit_sales ADD COLUMN is_invoiced INTEGER DEFAULT 0'); } catch (_) {}
      try { await db.execute('ALTER TABLE credit_sales ADD COLUMN invoice_id INTEGER'); } catch (_) {}
      
      // 2. Update Invoices table
      try { await db.execute('ALTER TABLE invoices ADD COLUMN generation_type TEXT DEFAULT "DIRECT"'); } catch (_) {} // DIRECT, CONSOLIDATED
      // party_id already exists in v7 migration check, but ensuring
      // (It was added in generic create table, but let's check)

      // 3. Ensure foreign keys if possible, or just index
      // SQLite ALTER doesn't support adding FK easily, so we rely on logic.
    }

    if (oldVersion < 13) {
      // Inventory Management Support (Lubes/Goods)
      try { await db.execute('ALTER TABLE products ADD COLUMN current_stock REAL DEFAULT 0'); } catch (_) {}
    }
    if (oldVersion < 14) {
      // Dip & Density Module
      await db.execute('''
        )
      ''');
    }

    if (oldVersion < 15) {
      // Strict ERP Audit Columns
      try { await db.execute('ALTER TABLE nozzle_sales ADD COLUMN created_at TEXT'); } catch (_) {}
      try { await db.execute('ALTER TABLE nozzle_sales ADD COLUMN edited_at TEXT'); } catch (_) {}
      try { await db.execute('ALTER TABLE nozzle_sales ADD COLUMN edited_by INTEGER'); } catch (_) {}
      try { await db.execute('ALTER TABLE nozzle_sales ADD COLUMN previous_readings TEXT'); } catch (_) {} // JSON of old values
    }
    
    if (oldVersion < 16) {
      // Daily Price Mandate
      await db.execute('''
        CREATE TABLE product_prices(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          product_id INTEGER NOT NULL,
          price REAL NOT NULL,
          date TEXT NOT NULL, -- YYYY-MM-DD
          updated_by INTEGER,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (product_id) REFERENCES products(id),
          UNIQUE(product_id, date)
        )
      ''');
    }
  }

   Future<void> _onCreate(Database db, int version) async {
    // 1. Users
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL,
        is_active INTEGER DEFAULT 1
      )
    ''');
    
    final bytes = utf8.encode('admin123');
    final hash = sha256.convert(bytes).toString();
    
    await db.insert('users', {
      'username': 'admin',
      'password_hash': hash,
      'role': 'Admin',
      'is_active': 1
    });

    // 2. MPDs (Machines) - NEW
    await db.execute('''
      CREATE TABLE mpds(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        code TEXT,
        is_active INTEGER DEFAULT 1
      )
    ''');

    // 3. Products
    await db.execute('''
      CREATE TABLE products(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL, -- Fuel, Lube, CNG, Goods
        unit TEXT DEFAULT 'Ltr',
        current_price REAL NOT NULL,
        current_stock REAL DEFAULT 0,
        is_active INTEGER DEFAULT 1
      )
    ''');

    // 4. Tanks
    await db.execute('''
      CREATE TABLE tanks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        product_id INTEGER NOT NULL,
        capacity REAL NOT NULL,
        current_stock REAL NOT NULL,
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    // 5. Nozzles - Updated with MPD Link
    await db.execute('''
      CREATE TABLE nozzles(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        mpd_id INTEGER NOT NULL,
        tank_id INTEGER, -- Nullable now (Assigned via Mapping)
        product_id INTEGER NOT NULL,
        current_reading REAL NOT NULL,
        last_closing_reading REAL DEFAULT 0,
        is_opening_locked INTEGER DEFAULT 1,
        is_active INTEGER DEFAULT 1,
        FOREIGN KEY (mpd_id) REFERENCES mpds (id),
        FOREIGN KEY (tank_id) REFERENCES tanks (id),
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    // 21. Nozzle Tank Mapping (NEW)
    await db.execute('''
      CREATE TABLE nozzle_tank_mapping(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nozzle_id INTEGER NOT NULL,
        tank_id INTEGER NOT NULL,
        is_active INTEGER DEFAULT 1,
        assigned_at TEXT NOT NULL,
        unassigned_at TEXT,
        FOREIGN KEY (nozzle_id) REFERENCES nozzles(id),
        FOREIGN KEY (tank_id) REFERENCES tanks(id)
      )
    ''');


    // 6. Employees
    await db.execute('''
      CREATE TABLE employees(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        mobile TEXT,
        role TEXT NOT NULL,
        is_active INTEGER DEFAULT 1,
        cash_balance REAL DEFAULT 0
      )
    ''');

    // 7. Parties
    await db.execute('''
      CREATE TABLE parties(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        mobile TEXT,
        limit_amount REAL DEFAULT 0,
        current_balance REAL DEFAULT 0,
        is_active INTEGER DEFAULT 1
      )
    ''');

    // 8. Daily Shifts
    await db.execute('''
      CREATE TABLE daily_shifts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        status TEXT NOT NULL,
        opened_by INTEGER NOT NULL,
        closed_by INTEGER,
        closed_at TEXT,
        total_sale_amount REAL DEFAULT 0,
        total_expense_amount REAL DEFAULT 0,
        total_collection_amount REAL DEFAULT 0,
        is_locked INTEGER DEFAULT 0
      )
    ''');

    // 9. Nozzle Sales
    await db.execute('''
      CREATE TABLE nozzle_sales(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        shift_id INTEGER NOT NULL,
        nozzle_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        employee_id INTEGER NOT NULL,
        start_reading REAL NOT NULL,
        end_reading REAL NOT NULL,
        test_qty REAL DEFAULT 0,
        rate REAL NOT NULL,
        sale_qty REAL GENERATED ALWAYS AS ((end_reading - start_reading) - test_qty) VIRTUAL,
        amount REAL GENERATED ALWAYS AS (((end_reading - start_reading) - test_qty) * rate) VIRTUAL,
        FOREIGN KEY (shift_id) REFERENCES daily_shifts (id),
        FOREIGN KEY (nozzle_id) REFERENCES nozzles (id),
        FOREIGN KEY (product_id) REFERENCES products (id),
        FOREIGN KEY (employee_id) REFERENCES employees (id)
      )
    ''');
    
    // 10. Counter Sales (Lubes etc) - NEW
    await db.execute('''
      CREATE TABLE counter_sales(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        shift_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        employee_id INTEGER NOT NULL,
        qty REAL NOT NULL,
        rate REAL NOT NULL,
        amount REAL GENERATED ALWAYS AS (qty * rate) VIRTUAL,
        FOREIGN KEY (shift_id) REFERENCES daily_shifts (id),
        FOREIGN KEY (product_id) REFERENCES products (id),
        FOREIGN KEY (employee_id) REFERENCES employees (id)
      )
    ''');

    // 11. Credit Sales
    await db.execute('''
      CREATE TABLE credit_sales(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        shift_id INTEGER NOT NULL,
        party_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        vehicle_no TEXT,
        slip_no TEXT,
        item_details TEXT,
        employee_id INTEGER NOT NULL,
        FOREIGN KEY (shift_id) REFERENCES daily_shifts (id),
        FOREIGN KEY (party_id) REFERENCES parties (id),
        FOREIGN KEY (employee_id) REFERENCES employees (id)
      )
    ''');

    // 12. Expenses
    await db.execute('''
      CREATE TABLE expenses(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        shift_id INTEGER NOT NULL,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        description TEXT,
        employee_id INTEGER NOT NULL,
        FOREIGN KEY (shift_id) REFERENCES daily_shifts (id),
        FOREIGN KEY (employee_id) REFERENCES employees (id)
      )
    ''');

    // 13. Purchases - NEW
    await db.execute('''
      CREATE TABLE purchases(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        vendor_id INTEGER, -- Optional if cash purchase
        product_id INTEGER, -- Can be null if asset
        type TEXT NOT NULL, -- Fuel, Lube, Asset
        quantity REAL DEFAULT 0,
        rate REAL DEFAULT 0,
        amount REAL NOT NULL,
        invoice_no TEXT,
        description TEXT,
        is_asset INTEGER DEFAULT 0,
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    // 14. Invoices (Billing) - NEW
    await db.execute('''
      CREATE TABLE invoices(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        party_id INTEGER,
        customer_name TEXT, -- For cash memo
        type TEXT NOT NULL, -- GST, Non-GST, Memo
        total_amount REAL NOT NULL,
        invoice_number TEXT UNIQUE
      )
    ''');

    // 15. Recoveries (Party) - NEW
    await db.execute('''
      CREATE TABLE recoveries(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        shift_id INTEGER NOT NULL,
        party_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        mode TEXT NOT NULL, -- Cash, Cheque, UPI
        reference_no TEXT,
        employee_id INTEGER NOT NULL,
        FOREIGN KEY (shift_id) REFERENCES daily_shifts (id),
        FOREIGN KEY (party_id) REFERENCES parties (id),
        FOREIGN KEY (employee_id) REFERENCES employees (id)
      )
    ''');

    // 16. Employee Recoveries / Advances - NEW
    await db.execute('''
      CREATE TABLE employee_recoveries(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        shift_id INTEGER NOT NULL,
        employee_id INTEGER NOT NULL,
        type TEXT NOT NULL, -- Advance, Recovery
        amount REAL NOT NULL,
        remarks TEXT,
        FOREIGN KEY (shift_id) REFERENCES daily_shifts (id),
        FOREIGN KEY (employee_id) REFERENCES employees (id)
      )
    ''');
    
    // 17. RO Settings
    await db.execute('''
      CREATE TABLE ro_settings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ro_name TEXT NOT NULL,
        company_name TEXT,
        sap_code TEXT,
        gst_number TEXT,
        address TEXT,
        city TEXT,
        state TEXT,
        pincode TEXT,
        location TEXT,
        phone TEXT,
        email TEXT,
        latitude REAL,
        longitude REAL,
        oil_company TEXT,
        updated_at TEXT
      )
    ''');
    
    // Insert default RO settings
    await db.insert('ro_settings', {
      'ro_name': 'My Petrol Pump',
      'updated_at': DateTime.now().toIso8601String(),
    });
    
    // 18. Alerts
    await db.execute('''
      CREATE TABLE alerts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        severity TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_read INTEGER DEFAULT 0
      )
    ''');
    
    // 19. Working Notes
    await db.execute('''
      CREATE TABLE working_notes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        content TEXT NOT NULL,
        created_by INTEGER NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    
    // 20. Nozzle Readings
    await db.execute('''
      CREATE TABLE nozzle_readings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nozzle_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        shift_id INTEGER NOT NULL,
        opening_reading REAL NOT NULL,
        closing_reading REAL NOT NULL,
        test_qty REAL DEFAULT 0,
        is_opening_manual INTEGER DEFAULT 0,
        manual_opening_reason TEXT,
        approved_by INTEGER,
        FOREIGN KEY (nozzle_id) REFERENCES nozzles(id),
        FOREIGN KEY (shift_id) REFERENCES daily_shifts(id)
      )
    ''');
  }

  // --- Auth ---
  Future<Map<String, dynamic>?> loginUser(String username, String password) async {
    final db = await database;
    final res = await db.query(
      'users',
      where: 'username = ? AND password_hash = ?',
      whereArgs: [username, password],
    );
    if (res.isNotEmpty) return res.first;
    return null;
  }

  Future<void> _checkAndSeedAdmin(Database db) async {
    // Check if admin user exists specifically
    final List<Map<String, dynamic>> result = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: ['admin'],
    );

    final bytes = utf8.encode('admin123');
    final hash = sha256.convert(bytes).toString();

    if (result.isEmpty) {
        // Create Admin if missing
        await db.insert('users', {
          'username': 'admin',
          'password_hash': hash,
          'role': 'Admin',
          'is_active': 1
        });
    } else {
        // Force Reset Admin Password to ensure access (Recovery Mode)
        await db.update(
          'users', 
          {
            'password_hash': hash,
            'is_active': 1 // Ensure active
          },
          where: 'username = ?',
          whereArgs: ['admin']
        );
    }
  }

  // --- CRUD METHODS (Helpers) ---
  
  // Tanks
  Future<List<FuelTankModel>> getTanks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tanks');
    return List.generate(maps.length, (i) => FuelTankModel.fromMap(maps[i]));
  }
  
  // Sales Helper
  Future<int> insertDailySale(DailySaleModel sale) async {
    final db = await database;
    return await db.insert('daily_shifts', sale.toMap());
  }

  // Generic Helpers
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(table, data);
  }

  Future<List<Map<String, dynamic>>> query(String table, {String? where, List<dynamic>? args, String? orderBy, int? limit}) async {
    final db = await database;
    return await db.query(table, where: where, whereArgs: args, orderBy: orderBy, limit: limit);
  }

  Future<int> update(String table, Map<String, dynamic> data, String where, List<dynamic> args) async {
    final db = await database;
    return await db.update(table, data, where: where, whereArgs: args);
  }
  
  // Maintenance
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
