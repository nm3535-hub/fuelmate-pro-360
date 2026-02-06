import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
// import '../../../../data/repositories/ro_settings_repository.dart'; // Unused
import '../../../../data/models/ro_settings_model.dart';

// RO Settings Repository Provider
// RO Settings Provider
final roSettingsProvider = FutureProvider<ROSettingsModel?>((ref) async {
  final repository = ref.watch(roSettingsRepositoryProvider);
  return repository.getSettings();
});

// RO Settings Controller
class ROSettingsController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  ROSettingsController(this.ref) : super(const AsyncValue.data(null));

  Future<void> updateSettings(ROSettingsModel settings) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(roSettingsRepositoryProvider);
      await repository.saveSettings(settings);
      ref.invalidate(roSettingsProvider); // Refresh provider
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final roSettingsControllerProvider =
    StateNotifierProvider<ROSettingsController, AsyncValue<void>>((ref) {
      return ROSettingsController(ref);
    });
