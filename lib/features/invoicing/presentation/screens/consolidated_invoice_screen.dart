import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/credit_sale_model.dart';
import '../../../../data/models/party_model.dart';
import '../../../master/data/master_repository.dart';
import '../controllers/invoice_controller.dart';
import 'package:intl/intl.dart';

class ConsolidatedInvoiceScreen extends ConsumerStatefulWidget {
  const ConsolidatedInvoiceScreen({super.key});

  @override
  ConsumerState<ConsolidatedInvoiceScreen> createState() => _ConsolidatedInvoiceScreenState();
}

class _ConsolidatedInvoiceScreenState extends ConsumerState<ConsolidatedInvoiceScreen> {
  int _currentStep = 0;
  
  // Step 1: Filter
  PartyModel? _selectedParty;
  
  // Step 2: Select
  List<CreditSaleModel> _uninvoicedSales = [];
  Set<int> _selectedSaleIds = {};
  bool _isLoadingSales = false;

  // Step 3: Preview
  // double _totalAmount = 0; // Unused, calculated on fly.

  @override
  Widget build(BuildContext context) {
    // Controller Listener
    ref.listen(invoiceControllerProvider, (prev, next) {
      if (next is AsyncData && next.value != null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invoice Generated Successfully!"), backgroundColor: Colors.green));
        Navigator.pop(context);
      } else if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${next.error}")));
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text("New Consolidated Invoice")),
      body: Stepper(
        type: StepperType.horizontal,
        currentStep: _currentStep,
        onStepContinue: _nextStep,
        onStepCancel: _currentStep > 0 ? () => setState(() => _currentStep--) : null,
        controlsBuilder: (ctx, details) {
           return Padding(
             padding: const EdgeInsets.only(top: 20),
             child: Row(
               children: [
                 if (_currentStep < 2)
                   ElevatedButton(
                     onPressed: details.onStepContinue, 
                     child: Text(_currentStep == 0 ? "Find Sales" : "Preview Invoice")
                   ),
                 if (_currentStep == 2)
                   ElevatedButton(
                     style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                     onPressed: details.onStepContinue, 
                     child: ref.watch(invoiceControllerProvider).isLoading 
                        ? const CircularProgressIndicator(color: Colors.white) 
                        : const Text("CONFIRM & GENERATE")
                   ),
                 const SizedBox(width: 12),
                 if (_currentStep > 0)
                   TextButton(onPressed: details.onStepCancel, child: const Text("Back")),
               ],
             ),
           );
        },
        steps: [
          Step(
            title: const Text("Filter"),
            content: _buildFilterStep(),
            isActive: _currentStep >= 0,
            state: _currentStep > 0 ? StepState.complete : StepState.editing,
          ),
          Step(
            title: const Text("Select Sales"),
            content: _buildSelectionStep(),
            isActive: _currentStep >= 1,
            state: _currentStep > 1 ? StepState.complete : StepState.editing,
          ),
          Step(
            title: const Text("Preview"),
            content: _buildPreviewStep(),
            isActive: _currentStep >= 2,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterStep() {
    return FutureBuilder<List<PartyModel>>(
      future: ref.read(masterRepositoryProvider).getParties(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Select Party for Consolidation", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            DropdownButtonFormField<PartyModel>(
              value: _selectedParty,
              items: snapshot.data!.map((p) => DropdownMenuItem(value: p, child: Text(p.name))).toList(),
              onChanged: (val) => setState(() => _selectedParty = val),
              decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "Party"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSelectionStep() {
    if (_isLoadingSales) return const Center(child: CircularProgressIndicator());
    if (_uninvoicedSales.isEmpty) return const Text("No uninvoiced sales found for this party.");

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Found ${_uninvoicedSales.length} Uni-invoiced Sales"),
            TextButton(
              onPressed: () {
                setState(() {
                  if (_selectedSaleIds.length == _uninvoicedSales.length) {
                    _selectedSaleIds.clear();
                  } else {
                    _selectedSaleIds = _uninvoicedSales.map((e) => e.id!).toSet();
                  }
                });
              }, 
              child: Text(_selectedSaleIds.length == _uninvoicedSales.length ? "Unselect All" : "Select All")
            ),
          ],
        ),
        Container(
          height: 300,
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
          child: ListView.separated(
            itemCount: _uninvoicedSales.length,
            separatorBuilder: (_,__) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final sale = _uninvoicedSales[index];
              final isSelected = _selectedSaleIds.contains(sale.id);
              return CheckboxListTile(
                value: isSelected,
                title: Text("Ref: ${sale.slipNo ?? 'N/A'} - ₹${sale.amount}"),
                subtitle: Text("Vehicle: ${sale.vehicleNo ?? '-'}"),
                secondary: const Icon(Icons.receipt_long),
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _selectedSaleIds.add(sale.id!);
                    } else {
                      _selectedSaleIds.remove(sale.id);
                    }
                  });
                },
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text("Selected: ${_selectedSaleIds.length} | Total: ₹${_calculateSelectedTotal()}", style: const TextStyle(fontWeight: FontWeight.bold)),
        )
      ],
    );
  }

  Widget _buildPreviewStep() {
    final selectedList = _uninvoicedSales.where((s) => _selectedSaleIds.contains(s.id)).toList();
    if (selectedList.isEmpty) return const Text("No items selected");

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
             Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
               const Text("INVOICE PREVIEW", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue)),
               Text("Date: ${DateFormat('dd-MMM-yyyy').format(DateTime.now())}"),
             ]),
             const Divider(),
             Row(children: [
               const Text("Bill To: ", style: TextStyle(fontWeight: FontWeight.bold)),
               Text(_selectedParty?.name ?? ""),
             ]),
             const SizedBox(height: 20),
             const Row(children: [
               Expanded(flex: 3, child: Text("Description", style: TextStyle(fontWeight: FontWeight.bold))),
               Expanded(flex: 1, child: Text("Amount", style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
             ]),
             const Divider(),
             SizedBox(
               height: 150,
               child: ListView.builder(
                 itemCount: selectedList.length,
                 itemBuilder: (c, i) {
                   final s = selectedList[i];
                   return Padding(
                     padding: const EdgeInsets.symmetric(vertical: 4),
                     child: Row(children: [
                       Expanded(flex: 3, child: Text("Slip: ${s.slipNo ?? '-'} | Veh: ${s.vehicleNo ?? '-'} | ${s.itemDetails ?? ''}", overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12))),
                       Expanded(flex: 1, child: Text("₹${s.amount.toStringAsFixed(2)}", textAlign: TextAlign.right)),
                     ]),
                   );
                 },
               ),
             ),
             const Divider(),
             Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
               const Text("TOTAL AMOUNT", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
               Text("₹${_calculateSelectedTotal().toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
             ]),
          ],
        ),
      ),
    );
  }

  double _calculateSelectedTotal() {
    double t = 0;
    for (var s in _uninvoicedSales) {
      if (_selectedSaleIds.contains(s.id)) t += s.amount;
    }
    return t;
  }

  Future<void> _nextStep() async {
    if (_currentStep == 0) {
      if (_selectedParty == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Select a Party")));
        return;
      }
      setState(() => _isLoadingSales = true);
      // Fetch Sales
      // We use ref.read because we are inside a function, but effectively tracking state locally for simplicity in Stepper
      final sales = await ref.read(uninvoicedSalesProvider(_selectedParty!.id!).future);
      setState(() {
        _uninvoicedSales = sales;
        _isLoadingSales = false;
        _currentStep++;
      });
    } else if (_currentStep == 1) {
      if (_selectedSaleIds.isEmpty) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Select at least one sale")));
         return;
      }
      setState(() => _currentStep++);
    } else if (_currentStep == 2) {
      // GENERATE
      final selectedList = _uninvoicedSales.where((s) => _selectedSaleIds.contains(s.id)).toList();
      await ref.read(invoiceControllerProvider.notifier).generateConsolidatedInvoice(
        partyId: _selectedParty!.id!, 
        customerName: _selectedParty!.name, 
        selectedSales: selectedList
      );
    }
  }
}
