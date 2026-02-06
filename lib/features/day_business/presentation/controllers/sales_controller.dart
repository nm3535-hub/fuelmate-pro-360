import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/nozzle_model.dart';
import '../../../../data/models/product_model.dart';
import '../../../../data/models/employee_model.dart';
import '../../../../data/models/shift_model.dart'; // [UPDATED]
import '../../../master/data/master_repository.dart'; // For fetching employees/products
import '../../data/sales_repository.dart';

// --- PROVIDERS ---

final salesControllerProvider = StateNotifierProvider<SalesController, AsyncValue<void>>((ref) {
  return SalesController(ref.read(salesRepositoryProvider), ref.read(masterRepositoryProvider), ref);
});

final activeNozzlesProvider = FutureProvider<List<NozzleModel>>((ref) async {
  return ref.read(salesRepositoryProvider).getActiveNozzles();
});

final openShiftProvider = FutureProvider<ShiftModel?>((ref) async {
  return ref.read(salesRepositoryProvider).getOpenShift();
});

final dailyPriceCheckProvider = FutureProvider.family<bool, String>((ref, date) {
  return ref.watch(salesRepositoryProvider).checkDailyPriceExists(date);
});

// --- CONTROLLER ---

class SalesController extends StateNotifier<AsyncValue<void>> {
  final SalesRepository _salesRepo;
  final MasterRepository _masterRepo;
  final Ref _ref;

  SalesController(this._salesRepo, this._masterRepo, this._ref) : super(const AsyncValue.data(null));

  // A. FUEL SALE
  // A. FUEL SALE (BATCH)
  Future<void> saveAllFuelSales(List<FuelSaleDTO> sales) async {
    state = const AsyncValue.loading();
    try {
      // 1. Validation
      for (var sale in sales) {
        if (sale.endReading < sale.startReading) {
          throw Exception("Nozzle #${sale.nozzleId}: Closing < Opening not allowed.");
        }
      }

      // 2. Save Batch
      await _salesRepo.saveBatchFuelSales(sales);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  // Legacy Single Save (keeping for compatibility if needed, but discouraged)
  Future<void> saveFuelSale({
    required int shiftId,
    required int nozzleId,
    required int productId,
    required int employeeId,
    required double startReading,
    required double endReading,
    required double testQty,
    required double rate,
  }) async {
    await saveAllFuelSales([
      FuelSaleDTO(
        shiftId: shiftId,
        nozzleId: nozzleId,
        productId: productId,
        employeeId: employeeId,
        startReading: startReading,
        endReading: endReading,
        testQty: testQty,
        rate: rate,
      )
    ]);
  }

  // B. LUBE SALE
  Future<void> saveLubeSale({
    required int shiftId,
    required int productId,
    required int employeeId,
    required double qty,
    required double rate,
  }) async {
    state = const AsyncValue.loading();
    try {
      final sale = LubeSaleDTO(
        shiftId: shiftId,
        productId: productId,
        employeeId: employeeId,
        qty: qty,
        rate: rate,
      );
      await _salesRepo.saveLubeSale(sale);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  // C. STOCK ENTRY
  Future<void> saveStockEntry({
    required String date,
    required int productId,
    required String type,
    required double quantity,
    required double rate,
    required String invoiceNo,
    required String description,
  }) async {
    state = const AsyncValue.loading();
    try {
      // Calculate Amount
      final amount = quantity * rate;
      
      final entry = StockEntryDTO(
        date: date,
        productId: productId,
        type: type,
        quantity: quantity,
        rate: rate,
        amount: amount,
        invoiceNo: invoiceNo,
        description: description,
      );
      
      await _salesRepo.saveStockEntry(entry);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  // A.2 UPDATE FUEL SALE (EDIT)
  Future<void> updateFuelSale(FuelSaleDTO sale) async {
    state = const AsyncValue.loading();
    try {
      if (sale.endReading < sale.startReading) {
        throw Exception("Closing < Opening not allowed (Nozzle #${sale.nozzleId})");
      }
      await _salesRepo.updateFuelSale(sale);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  // Helper fetchers
  Future<List<FuelSaleDTO>> getSalesForShift(int shiftId) async {
    return _salesRepo.getSalesForShift(shiftId);
  }

  Future<List<FuelSaleDTO>> getFilteredSales({
    required String startDate,
    required String endDate,
    int? shiftId,
    int? productId,
    List<int>? employeeIds,
  }) async {
    return _salesRepo.getFilteredSales(
      startDate: startDate,
      endDate: endDate,
      shiftId: shiftId,
      productId: productId,
      employeeIds: employeeIds,
    );
  }

  Future<List<EmployeeModel>> getAttendants() async {
    return _masterRepo.getEmployees(role: "Attendant"); // Assuming 'Attendant' role exists
  }
  
  // --- DAILY PRICE MANDATE ---
  Future<bool> checkDailyPriceExists(String date) async {
    return _salesRepo.checkDailyPriceExists(date);
  }
  
  Future<double?> getDailyPrice(int productId, String date) async {
    return _salesRepo.getDailyPrice(productId, date);
  }
  
  Future<void> saveDailyPrices(List<Map<String, dynamic>> prices) async {
    state = const AsyncValue.loading();
    try {
      await _salesRepo.saveDailyPrices(prices);
      // Invalidate the check for ANY date present in the update list.
      // Usually all prices are for same date.
      if (prices.isNotEmpty) {
        final date = prices.first['date'] as String;
        _ref.invalidate(dailyPriceCheckProvider(date));
      }
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

