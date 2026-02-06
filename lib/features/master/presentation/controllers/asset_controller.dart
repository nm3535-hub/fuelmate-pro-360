import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../data/models/fuel_tank_model.dart';
import '../../../../data/models/nozzle_model.dart';

// Providers for data fetching
final tankListProvider = FutureProvider<List<FuelTankModel>>((ref) async {
  final repository = ref.watch(masterRepositoryProvider);
  return repository.getTanks();
});

final nozzleListProvider = FutureProvider<List<NozzleModel>>((ref) async {
  final repository = ref.watch(masterRepositoryProvider);
  return repository.getAllNozzles();
});

class AssetController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  AssetController(this.ref) : super(const AsyncValue.data(null));

  // FIXED: Nozzle Assignment Logic (New)
  Future<void> assignNozzle({required int nozzleId, required int tankId}) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(masterRepositoryProvider);
      
      await repository.assignNozzleToTank(nozzleId, tankId);
      
      // Refresh providers
      ref.invalidate(nozzleListProvider);
      ref.invalidate(tankListProvider); 

      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // Tank Add Logic
  Future<void> addTank({
    required String name,
    required int productId,
    required double capacity,
    required double stock,
  }) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(masterRepositoryProvider);
      final tank = FuelTankModel(
        name: name,
        productId: productId,
        capacity: capacity,
        currentStock: stock,
      );

      await repository.addTank(tank);
      ref.invalidate(tankListProvider);

      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final assetControllerProvider =
    StateNotifierProvider<AssetController, AsyncValue<void>>((ref) {
      return AssetController(ref);
    });
