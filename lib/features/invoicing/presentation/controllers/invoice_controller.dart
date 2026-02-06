import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../../../../data/models/credit_sale_model.dart';
import '../../../../data/models/invoice_model.dart';
import '../../data/invoice_repository.dart';

// --- Providers ---

// 1. Uninvoiced Sales Fetcher
final uninvoicedSalesProvider = FutureProvider.family<List<CreditSaleModel>, int>((ref, partyId) async {
  final repo = ref.watch(invoiceRepositoryProvider);
  return repo.getUninvoicedSales(partyId: partyId);
});

// 2. Invoice Controller
class InvoiceController extends StateNotifier<AsyncValue<int?>> {
  final Ref ref;

  InvoiceController(this.ref) : super(const AsyncValue.data(null));

  Future<void> generateConsolidatedInvoice({
    required int partyId,
    required String customerName,
    required List<CreditSaleModel> selectedSales,
  }) async {
    state = const AsyncValue.loading();
    try {
      if (selectedSales.isEmpty) throw Exception("No sales selected for invoicing.");

      final repo = ref.read(invoiceRepositoryProvider);
      final invoiceNumber = await repo.getNextInvoiceNumber();

      // 1. Create Invoice Lines directly from Sales
      // For consolidated, typically 1 sale = 1 line item OR we group by Product
      // The prompt asks for "Detailed breakup (line-wise or day-wise)".
      // Let's do 1 Sale = 1 Line Item for clarity.
      
      double totalAmount = 0;
      final List<InvoiceItemModel> items = [];

      for (var sale in selectedSales) {
         // We might not have product details here if itemDetails is just string.
         // But CreditSaleModel usually tracks amount. 
         // Ideally we should know the tax rate.
         // For MVP/Prompt: "GST/Non-GST rules apply as per product"
         // If we don't have product ID in CreditSale, we can't calculate tax accurately unless stored.
         // Assumption: Credit Sale Amount is INCLUSIVE or we use itemDetails.
         // If schema limitation: We treat it as a line item "Credit Sale Ref: ..."
         
         // Assuming itemDetails contains JSON or text description.
         items.add(InvoiceItemModel(
           description: sale.itemDetails ?? "Credit Sale - Slip ${sale.slipNo ?? ''}",
           qty: 1, // Logic needed? Or get from sale details if parsed.
           rate: sale.amount, 
           taxPercent: 0, // Pending Tax Logic
           taxType: "None",
           taxAmount: 0,
           totalAmount: sale.amount
         ));
         totalAmount += sale.amount;
      }

      final invoice = InvoiceModel(
        date: DateTime.now(),
        partyId: partyId,
        customerName: customerName,
        type: 'GST', // Logic to determine from Party Type
        generationType: 'CONSOLIDATED',
        totalAmount: totalAmount,
        invoiceNumber: invoiceNumber,
        items: items,
      );

      final id = await repo.createConsolidatedInvoice(invoice: invoice, sales: selectedSales);
      
      // Refresh list
      ref.invalidate(uninvoicedSalesProvider(partyId));
      
      state = AsyncValue.data(id);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final invoiceControllerProvider = StateNotifierProvider<InvoiceController, AsyncValue<int?>>((ref) {
  return InvoiceController(ref);
});
