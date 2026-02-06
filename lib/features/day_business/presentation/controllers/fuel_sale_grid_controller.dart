import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../data/models/nozzle_model.dart';
import '../../../../data/models/product_model.dart';
import '../../../../data/models/employee_model.dart';
import '../../../../data/models/fuel_tank_model.dart'; // Fixed tank model import if it was wrong, assuming relative path is correct now
import '../../../../data/models/nozzle_reading_model.dart';
import '../../../../data/models/nozzle_sale_model.dart'; // Added
import '../../../day_business/presentation/controllers/day_business_controller.dart';
// For NozzleSale

// --- Data Classes ---

class FuelSaleRow {
  final NozzleModel nozzle;
  final FuelTankModel tank;
  final ProductModel product;
  final double openingReading;
  
  // Mutable Fields
  double closingReading;
  double testQty;
  int? employeeId;
  
  // Computed
  double get saleQty => (closingReading - openingReading - testQty).clamp(0, double.infinity);
  double get amount => saleQty * product.currentPrice;
  
  // UI State
  TextEditingController closingCtrl;
  TextEditingController testCtrl;

  FuelSaleRow({
    required this.nozzle,
    required this.tank,
    required this.product,
    required this.openingReading,
    this.closingReading = 0.0,
    this.testQty = 0.0,
    this.employeeId,
  }) : closingCtrl = TextEditingController(text: closingReading == 0 ? '' : closingReading.toStringAsFixed(2)),
       testCtrl = TextEditingController(text: testQty.toStringAsFixed(2));

  void dispose() {
    closingCtrl.dispose();
    testCtrl.dispose();
  }
}

class FuelSaleGridState {
  final bool isLoading;
  final List<FuelSaleRow> rows;
  final List<EmployeeModel> employees;
  final String? error;

  FuelSaleGridState({
    this.isLoading = false,
    this.rows = const [],
    this.employees = const [],
    this.error,
  });

  FuelSaleGridState copyWith({
    bool? isLoading,
    List<FuelSaleRow>? rows,
    List<EmployeeModel>? employees,
    String? error,
  }) {
    return FuelSaleGridState(
      isLoading: isLoading ?? this.isLoading,
      rows: rows ?? this.rows,
      employees: employees ?? this.employees,
      error: error, // Clear error if not provided
    );
  }
}

// --- Controller ---

class FuelSaleGridController extends StateNotifier<FuelSaleGridState> {
  final Ref ref;

  FuelSaleGridController(this.ref) : super(FuelSaleGridState());

  Future<void> loadData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final masterRepo = ref.read(masterRepositoryProvider);
      final readingRepo = ref.read(nozzleReadingRepositoryProvider);
      final shift = ref.read(currentShiftProvider).value;

      if (shift == null || shift.status != 'Open') {
         throw Exception("No open shift found. Please start a shift first.");
      }

      // 1. Fetch Master Data
      final nozzles = await masterRepo.getAllNozzles(); // Ensure this exists or use getAll
      final activeNozzles = nozzles.where((n) => n.isActive).toList();
      final tanks = await masterRepo.getTanks();
      final products = await masterRepo.getProducts();
      final employees = await masterRepo.getEmployees();
      final activeEmployees = employees.where((e) => e.isActive && e.role == 'Attendant').toList();

      List<FuelSaleRow> newRows = [];

      for (var nozzle in activeNozzles) {
        final tank = tanks.firstWhere((t) => t.id == nozzle.tankId, orElse: () => FuelTankModel(id: -1, name: 'Unknown', productId: -1, capacity: 0, currentStock: 0));
        if (tank.id == -1) continue;

        final product = products.firstWhere((p) => p.id == tank.productId, orElse: () => ProductModel(id: -1, name: 'Unknown', currentPrice: 0, type: 'Fuel', unit: 'L'));
        
        // 2. Fetch Opening Reading
        // Logic: Try to find existing reading for THIS shift first (if editing).
        // If not, find Last Closing of previous.
        double opening = 0.0;
        double closing = 0.0;
        double test = 0.0;
        int? empId;

        final currentReading = await readingRepo.getReadingByNozzleAndShift(nozzle.id!, shift.id!);
        
        if (currentReading != null) {
          opening = currentReading.openingReading;
          closing = currentReading.closingReading;
          test = currentReading.testQty;
          // empId = currentReading.attendantId; // Removed as it doesn't exist in model
        } else {
          final lastClosing = await readingRepo.getLastClosingReading(nozzle.id!, shift.date);
          opening = lastClosing ?? nozzle.currentReading;
          // default closing to opening for easier entry ? or 0.
          closing = opening; 
        }

        newRows.add(FuelSaleRow(
          nozzle: nozzle,
          tank: tank,
          product: product,
          openingReading: opening,
          closingReading: closing,
          testQty: test,
          employeeId: empId,
        ));
      }

      state = state.copyWith(
        isLoading: false,
        rows: newRows,
        employees: activeEmployees,
      );

    } catch (e, st) {
      state = state.copyWith(isLoading: false, error: e.toString());
      debugPrintStack(stackTrace: st);
    }
  }

  void updateClosing(int index, String val) {
    // We update the model directly, as TextEditingController handles the UI
    final row = state.rows[index];
    final closing = double.tryParse(val) ?? 0.0;
    row.closingReading = closing;
    // Trigger UI rebuild for calculations if needed?
    // Since we are using controllers, the text field updates. But the totals (Amount) needs setState.
    // We can just clone the list to trigger rebuild
    state = state.copyWith(rows: List.from(state.rows));
  }

  void updateTest(int index, String val) {
    final row = state.rows[index];
    row.testQty = double.tryParse(val) ?? 0.0;
    state = state.copyWith(rows: List.from(state.rows));
  }
  
  void updateEmployee(int index, int? empId) {
    final row = state.rows[index];
    row.employeeId = empId;
    state = state.copyWith(rows: List.from(state.rows));
  }

  Future<void> saveAll() async {
    state = state.copyWith(isLoading: true);
    try {
      final readingRepo = ref.read(nozzleReadingRepositoryProvider);
      final shift = ref.read(currentShiftProvider).value!;

      for (var row in state.rows) {
        // Validation per row
        if (row.closingReading < row.openingReading) {
           throw Exception("Error at ${row.nozzle.name}: Closing < Opening");
        }
        
        // Skip if no change? No, we should save 0 sales too if shift is active.
        
        // 1. Save Sale Record (Financial)
        final sale = NozzleSaleModel(
           shiftId: shift.id!,
           nozzleId: row.nozzle.id!,
           productId: row.product.id!,
           employeeId: row.employeeId ?? 0, 
           startReading: row.openingReading,
           endReading: row.closingReading,
           testQty: row.testQty,
           rate: row.product.currentPrice,
        );
        
        final dayRepo = ref.read(dayBusinessRepositoryProvider);
        await dayRepo.addNozzleSale(sale);

        // 2. Save Reading Record (Meter)
        final reading = NozzleReadingModel(
           shiftId: shift.id!,
           nozzleId: row.nozzle.id!,
           openingReading: row.openingReading,
           closingReading: row.closingReading,
           testQty: row.testQty,
           // attendantId: row.employeeId ?? 0, // Removed as per model definition
           date: DateTime.now(),
           isOpeningManual: false 
        );
        
        await readingRepo.saveReading(reading);
      }

      state = state.copyWith(isLoading: false);
      // Maybe show success?
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
}

final fuelSaleGridProvider = StateNotifierProvider.autoDispose<FuelSaleGridController, FuelSaleGridState>((ref) {
  return FuelSaleGridController(ref);
});
