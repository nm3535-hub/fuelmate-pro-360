import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../data/models/nozzle_model.dart';
import '../../../../data/models/nozzle_sale_model.dart';
import '../../../../data/models/nozzle_reading_model.dart';
import '../../../../data/models/product_model.dart';

// --- Providers for Sales Screen ---

// 1. Get Nozzles with Products attached
final activeNozzlesProvider = FutureProvider<List<NozzleModel>>((ref) async {
  // Use asset controller logic or repo directly
  final repo = ref.watch(masterRepositoryProvider);
  return repo.getAllNozzles(); // In real app, filter by Active
});

// 2. Controller for handling validation and saving of sales
class SalesEntryController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  SalesEntryController(this.ref) : super(const AsyncValue.data(null));

  Future<void> saveSale({
    required int shiftId,
    required NozzleModel nozzle,
    required ProductModel product, // To get price
    required double startReading,
    required double endReading,
    required double testQty,
    required int employeeId,
    bool isOpeningManual = false,
    String? manualReason,
  }) async {
    state = const AsyncValue.loading();
    try {
      // Logic: Sale = (End - Start) - Test
      // Amount = Sale * Rate
      
      if (endReading < startReading) {
        throw Exception("Closing reading cannot be less than Opening reading!");
      }
      
      final saleQty = (endReading - startReading) - testQty;
      if (saleQty < 0) {
         throw Exception("Negative Sale Quantity! Check Testing Qty.");
      }

      final rate = product.currentPrice;

      // 1. Save Legacy Nozzle Sale (for DayBook/Shift Summary)
      final sale = NozzleSaleModel(
        shiftId: shiftId,
        nozzleId: nozzle.id!,
        productId: product.id!,
        employeeId: employeeId,
        startReading: startReading,
        endReading: endReading,
        testQty: testQty,
        rate: rate,
      );

      final dayRepo = ref.read(dayBusinessRepositoryProvider);
      await dayRepo.addNozzleSale(sale);
      
      // 2. Save Nozzle Reading (for Auto-Opening Logic)
      final reading = NozzleReadingModel(
        nozzleId: nozzle.id!,
        shiftId: shiftId,
        openingReading: startReading,
        closingReading: endReading,
        testQty: testQty,
        // saleQty is a getter, not a constructor param
        date: DateTime.now(),
        isOpeningManual: isOpeningManual,
        manualOpeningReason: manualReason,
      );
      
      final readingRepo = ref.read(nozzleReadingRepositoryProvider);
      await readingRepo.saveReading(reading);

      // 3. Update Nozzle Master Data (Closing = Next Opening)
      final masterRepo = ref.read(masterRepositoryProvider);
      await masterRepo.updateNozzleReadings(
        nozzle.id!, 
        endReading, // Current Reading becomes Closing
        endReading  // Last Closing Reading
      );
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
  Future<void> saveBulk({
    required int shiftId,
    required List<Map<String, dynamic>> entries, // List of {nozzle, product, start, end, test, employeeId?}
  }) async {
    state = const AsyncValue.loading();
    try {
       final List<NozzleSaleModel> salesToSave = [];
       final List<NozzleReadingModel> readingsToSave = [];
       final Map<int, double> nextOpenings = {};

       for (var entry in entries) {
          final NozzleModel nozzle = entry['nozzle'];
          final ProductModel product = entry['product'];
          final double start = entry['start'];
          final double end = entry['end'];
          final double test = entry['test'];
          final int? employeeId = entry['employeeId'];
          
          if (end < start) {
            throw Exception("Nozzle ${nozzle.name}: Closing reading cannot be less than Opening.");
          }
          
          final saleQty = (end - start) - test;
          if (saleQty < 0) {
             throw Exception("Nozzle ${nozzle.name}: Negative Sale Quantity.");
          }

          if (saleQty > 0 && employeeId == null) {
             throw Exception("Nozzle ${nozzle.name}: Attendant is mandatory for sales.");
          }
          
          // Prepare Sale Model (Only if > 0, handled by Repo, but we create object here)
          // We must provide a dummy employeeId if null, but it won't be inserted by repo if qty=0
          // effectively. Or we can filter here.
          if (saleQty > 0) {
            salesToSave.add(NozzleSaleModel(
              shiftId: shiftId,
              nozzleId: nozzle.id!,
              productId: product.id!,
              employeeId: employeeId!, // Validated above
              startReading: start,
              endReading: end,
              testQty: test,
              rate: product.currentPrice,
            ));
          }

          // Prepare Reading Model (Always save)
          readingsToSave.add(NozzleReadingModel(
            nozzleId: nozzle.id!,
            shiftId: shiftId,
            openingReading: start,
            closingReading: end,
            testQty: test,
            date: DateTime.now(),
            isOpeningManual: entry['isManual'] ?? false,
            manualOpeningReason: entry['manualReason'],
          ));
          
          nextOpenings[nozzle.id!] = end;
       }
       
       if (readingsToSave.isEmpty) {
          throw Exception("No readings to save.");
       }

       final repo = ref.read(dayBusinessRepositoryProvider);
       await repo.saveBulkSales(
         sales: salesToSave,
         readings: readingsToSave,
         nextOpeningReadings: nextOpenings
       );

       state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final salesEntryControllerProvider = StateNotifierProvider<SalesEntryController, AsyncValue<void>>((ref) {
  return SalesEntryController(ref);
});
