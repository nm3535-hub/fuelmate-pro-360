import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/purchase_model.dart';
import '../../providers/financial_providers.dart';

final purchaseListProvider = FutureProvider<List<PurchaseModel>>((ref) async {
  final repo = ref.watch(financialRepositoryProvider);
  return repo.getPurchases();
});

class PurchaseController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  PurchaseController(this.ref) : super(const AsyncValue.data(null));

  Future<void> addPurchase(PurchaseModel purchase) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(financialRepositoryProvider);
      await repo.addPurchase(purchase);
      ref.invalidate(purchaseListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final purchaseControllerProvider = StateNotifierProvider<PurchaseController, AsyncValue<void>>((ref) {
  return PurchaseController(ref);
});
