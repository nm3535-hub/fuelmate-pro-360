import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../data/models/credit_sale_model.dart';
import '../../../../data/models/party_model.dart';
import '../../../master/presentation/controllers/party_controller.dart';

// --- Controllers ---
class CreditSaleController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  CreditSaleController(this.ref) : super(const AsyncValue.data(null));

  Future<void> addCreditSale({
    required int shiftId,
    required PartyModel party,
    required double amount,
    required int employeeId,
    String? vehicleNo,
    String? slipNo,
    String? details,
  }) async {
    state = const AsyncValue.loading();
    try {
      // 1. Credit Limit Check
      if (party.limitAmount > 0) {
        if ((party.currentBalance + amount) > party.limitAmount) {
          throw Exception("Credit Limit Exceeded! Limit: ₹${party.limitAmount}, Current: ₹${party.currentBalance}");
        }
      }

      final sale = CreditSaleModel(
        shiftId: shiftId,
        partyId: party.id!,
        amount: amount,
        employeeId: employeeId,
        vehicleNo: vehicleNo,
        slipNo: slipNo,
        itemDetails: details,
      );

      final repo = ref.read(dayBusinessRepositoryProvider);
      await repo.addCreditSale(sale);
      
      // Refresh Parties to show updated balance immediately
      ref.invalidate(partyListProvider); 
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final creditSaleControllerProvider = StateNotifierProvider<CreditSaleController, AsyncValue<void>>((ref) {
  return CreditSaleController(ref);
});
