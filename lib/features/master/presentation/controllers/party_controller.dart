import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../data/models/party_model.dart';

// --- Provider ---
final partyListProvider = FutureProvider<List<PartyModel>>((ref) async {
  final repository = ref.watch(masterRepositoryProvider);
  return repository.getParties();
});

// --- Controller ---
class PartyController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  PartyController(this.ref) : super(const AsyncValue.data(null));

  Future<void> addParty({
    required String name,
    required String type,
    String? mobile,
    double limit = 0.0,
    double openingBalance = 0.0,
  }) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(masterRepositoryProvider);
      final party = PartyModel(
        name: name,
        type: type,
        mobile: mobile,
        limitAmount: limit,
        currentBalance: openingBalance,
      );
      await repository.addParty(party);
      ref.invalidate(partyListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final partyControllerProvider = StateNotifierProvider<PartyController, AsyncValue<void>>((ref) {
  return PartyController(ref);
});
