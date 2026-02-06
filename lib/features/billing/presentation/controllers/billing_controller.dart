import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/invoice_model.dart';
import '../../../purchase/providers/financial_providers.dart';

final invoiceListProvider = FutureProvider<List<InvoiceModel>>((ref) async {
  final repo = ref.watch(financialRepositoryProvider);
  return repo.getInvoices();
});

class BillingController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  BillingController(this.ref) : super(const AsyncValue.data(null));

  Future<void> createInvoice(InvoiceModel invoice) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(financialRepositoryProvider);
      await repo.addInvoice(invoice);
      ref.invalidate(invoiceListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final billingControllerProvider = StateNotifierProvider<BillingController, AsyncValue<void>>((ref) {
  return BillingController(ref);
});
