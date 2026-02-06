import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../data/models/daily_shift_model.dart';
import '../../../../data/models/product_model.dart';

// --- Providers ---
final currentShiftProvider = FutureProvider<DailyShiftModel?>((ref) async {
  final repository = ref.watch(dayBusinessRepositoryProvider);
  return repository.getOpenShift();
});

// --- Controller ---
class DayBusinessController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  DayBusinessController(this.ref) : super(const AsyncValue.data(null));

  // 1. Start Day / Shift
  Future<void> startShift(int userId, List<Map<String, dynamic>> confirmedReadings) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(dayBusinessRepositoryProvider);
      
      // Check if already open
      final existing = await repository.getOpenShift();
      if (existing != null) {
        throw Exception("A shift is already open!");
      }

      // --- STEP 1: CREATE SHIFT ---
      final shift = DailyShiftModel(
        date: DateTime.now(),
        openedBy: userId,
        status: 'Open',
      );
      
      final shiftId = await repository.startShift(shift);

      // --- STEP 2: SAVE CONFIRMED OPENING READINGS ---
      // We must map them to current time and shiftId
      final nowStr = DateTime.now().toIso8601String();
      List<Map<String, dynamic>> finalReadings = [];

      for (var reading in confirmedReadings) {
         finalReadings.add({
           'nozzle_id': reading['nozzle_id'],
           'date': nowStr,
           'shift_id': shiftId,
           'opening_reading': reading['opening_reading'],
           'closing_reading': reading['opening_reading'], // Start with same
           'test_qty': 0.0,
           'is_opening_manual': reading['is_manual'] ?? 0,
         });
      }

      if (finalReadings.isNotEmpty) {
         await repository.initDayNozzleReadings(finalReadings);
      }

      ref.invalidate(currentShiftProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // 2. Update Product Rates for the Day
  Future<void> updateRates(Map<int, double> newRates) async {
    state = const AsyncValue.loading();
    try {
      final masterRepo = ref.read(masterRepositoryProvider);
      // Update each product's price
      for (var entry in newRates.entries) {
        // We need to fetch the product first to keep other fields valid
        // Ideally, we should have a partial update or a specific updatePrice method
        // For MVP, we will fetch -> update -> save
        // Optimization: Create updatePrice(id, price) in repo.
        // For now, let's assume valid data.
        
        // This is simplified. In a real app, we log price history table too.
        // We will just update the master product price for now.
        final products = await masterRepo.getProducts();
        final product = products.firstWhere((p) => p.id == entry.key);
        
        final updated = ProductModel(
          id: product.id,
          name: product.name,
          type: product.type,
          unit: product.unit,
          currentPrice: entry.value,
          isActive: product.isActive,
        );
        
        await masterRepo.updateProduct(updated);
      }
      ref.invalidate(masterRepositoryProvider); // Refresh product list everywhere
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // 3. Close Shift
  Future<void> closeShift(int shiftId, int userId, double totalSale, double totalExpense) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(dayBusinessRepositoryProvider);
      await repository.closeShift(shiftId, userId, totalSale, totalExpense);
      ref.refresh(currentShiftProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final dayBusinessControllerProvider = StateNotifierProvider<DayBusinessController, AsyncValue<void>>((ref) {
  return DayBusinessController(ref);
});
