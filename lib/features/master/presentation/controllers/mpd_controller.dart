import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/mpd_model.dart';
import '../../../../data/models/nozzle_model.dart';
import '../../../../core/providers/core_providers.dart';

final mpdListProvider = FutureProvider<List<MpdModel>>((ref) async {
  final repo = ref.watch(masterRepositoryProvider);
  return repo.getMpds();
});

class MpdController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  MpdController(this.ref) : super(const AsyncValue.data(null));

  Future<void> addMpd(String name, String code) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(masterRepositoryProvider);
      await repo.addMpd(MpdModel(name: name, code: code));
      ref.invalidate(mpdListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> disableMpd(int mpdId) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(masterRepositoryProvider);
      await repo.disableMpd(mpdId);
      ref.invalidate(mpdListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // New: Add Nozzle Logic (moved from AssetController)
  Future<void> addNozzle({
    required String name,
    required int mpdId,
    required int productId,
    required double currentReading,
  }) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(masterRepositoryProvider);
      final nozzle = NozzleModel(
        name: name,
        mpdId: mpdId,
        productId: productId,
        tankId: null, // Not assigned yet
        currentReading: currentReading,
      );
      await repo.addNozzle(nozzle);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final mpdControllerProvider = StateNotifierProvider<MpdController, AsyncValue<void>>((ref) {
  return MpdController(ref);
});
