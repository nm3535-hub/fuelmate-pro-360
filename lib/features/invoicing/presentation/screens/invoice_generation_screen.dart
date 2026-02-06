import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../data/models/invoice_model.dart';
import '../../data/invoice_repository.dart';
import '../../services/pdf_invoice_service.dart';

// Providers
final invoiceRepositoryProvider = Provider((ref) => InvoiceRepository(DatabaseHelper()));
final pdfServiceProvider = Provider((ref) => PdfInvoiceService());

class InvoiceGenerationScreen extends ConsumerStatefulWidget {
  const InvoiceGenerationScreen({super.key});

  @override
  ConsumerState<InvoiceGenerationScreen> createState() => _InvoiceGenerationScreenState();
}

class _InvoiceGenerationScreenState extends ConsumerState<InvoiceGenerationScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Header Fields
  int? _selectedPartyId;
  String _customerName = "Cash Customer";
  String? _vehicleNo; 
  final DateTime _date = DateTime.now();

  // Line Items
  final List<InvoiceItemModel> _items = [];
  
  // Totals
  double _subTotal = 0;
  double _totalTax = 0;
  double _grandTotal = 0;

  @override
  void initState() {
    super.initState();
    _addItem(); // Start with one empty row
  }

  void _addItem() {
    setState(() {
      _items.add(InvoiceItemModel(
        description: "",
        qty: 1,
        rate: 0,
        taxPercent: 5,
        taxType: "GST",
        taxAmount: 0,
        totalAmount: 0,
        hsnCode: "",
      ));
    });
  }

  void _removeItem(int index) {
    if (_items.length > 1) {
      setState(() {
        _items.removeAt(index);
        _calculateTotals();
      });
    }
  }

  void _updateItem(int index, InvoiceItemModel newItem) {
    setState(() {
      // Auto calc tax and total for the row
      final baseAmt = newItem.qty * newItem.rate;
      final taxAmt = baseAmt * (newItem.taxPercent / 100);
      final totalAmt = baseAmt + taxAmt;

      _items[index] = InvoiceItemModel(
        description: newItem.description,
        hsnCode: newItem.hsnCode,
        qty: newItem.qty,
        rate: newItem.rate,
        taxPercent: newItem.taxPercent,
        taxType: newItem.taxType,
        taxAmount: taxAmt,
        totalAmount: totalAmt,
      );
      _calculateTotals();
    });
  }

  void _calculateTotals() {
    double sub = 0;
    double tax = 0;
    for (var item in _items) {
      sub += (item.qty * item.rate);
      tax += item.taxAmount;
    }
    setState(() {
      _subTotal = sub;
      _totalTax = tax;
      _grandTotal = sub + tax;
    });
  }

  Future<void> _saveAndPrint() async {
    if (!_formKey.currentState!.validate()) return;

    final repo = ref.read(invoiceRepositoryProvider);
    final invNo = await repo.getNextInvoiceNumber();

    final invoice = InvoiceModel(
      date: _date,
      partyId: _selectedPartyId,
      customerName: _customerName,
      type: "GST",
      invoiceNumber: invNo,
      subTotal: _subTotal,
      totalTax: _totalTax,
      roundOff: 0.0, // Implement Logic if needed
      totalAmount: _grandTotal,
      vehicleNo: _vehicleNo,
      items: _items,
       generationType: 'DIRECT',
    );

    // Save
    await repo.createDirectInvoice(invoice);

    // Print
    await ref.read(pdfServiceProvider).generateAndPrint(invoice);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Invoice $invNo Saved & Printed!")));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("New Invoice")),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: _customerName,
                          decoration: const InputDecoration(labelText: "Customer Name"),
                          onChanged: (v) => _customerName = v,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(labelText: "Vehicle No"),
                          onChanged: (v) => _vehicleNo = v,
                        ),
                      ),
                       const SizedBox(width: 16),
                      Text("Date: ${DateFormat('dd-MMM-yyyy').format(_date)}"),
                    ],
                  ),
                ),
              ),
            ),

            // Items List
            Expanded(
              child: ListView.builder(
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          // Desc
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              initialValue: item.description,
                              decoration: const InputDecoration(labelText: "Item Desc"),
                              onChanged: (v) => _updateItem(index,InvoiceItemModel(
                                description: v,
                                qty: item.qty,
                                rate: item.rate,
                                taxPercent: item.taxPercent,
                                taxType: item.taxType,
                                taxAmount: 0, totalAmount: 0, // Recalc in _updateItem
                              )), 
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Qty
                          Expanded(
                            flex: 1,
                            child: TextFormField(
                              initialValue: item.qty.toString(),
                              decoration: const InputDecoration(labelText: "Qty"),
                              keyboardType: TextInputType.number,
                              onChanged: (v) => _updateItem(index,InvoiceItemModel(
                                description: item.description,
                                qty: double.tryParse(v) ?? 0,
                                rate: item.rate,
                                taxPercent: item.taxPercent,
                                taxType: item.taxType,
                                taxAmount: 0, totalAmount: 0,
                              )),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Rate
                          Expanded(
                            flex: 1,
                            child: TextFormField(
                              initialValue: item.rate.toString(),
                              decoration: const InputDecoration(labelText: "Rate"),
                              keyboardType: TextInputType.number,
                               onChanged: (v) => _updateItem(index,InvoiceItemModel(
                                description: item.description,
                                qty: item.qty,
                                rate: double.tryParse(v) ?? 0,
                                taxPercent: item.taxPercent,
                                taxType: item.taxType,
                                taxAmount: 0, totalAmount: 0,
                              )),
                            ),
                          ),
                           const SizedBox(width: 8),
                          // Tax %
                          DropdownButton<double>(
                            value: item.taxPercent,
                            items: [0, 5, 12, 18, 28].map((e) => DropdownMenuItem(value: e.toDouble(), child: Text("$e%"))).toList(),
                            onChanged: (v) {
                               if (v!=null) {
                                 _updateItem(index, InvoiceItemModel(
                                description: item.description,
                                qty: item.qty,
                                rate: item.rate,
                                taxPercent: v,
                                taxType: item.taxType,
                                taxAmount: 0, totalAmount: 0,
                              ));
                               }
                            },
                          ),
                           const SizedBox(width: 8),
                           Text("Total: ${item.totalAmount.toStringAsFixed(2)}"),
                           IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _removeItem(index)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton.icon(onPressed: _addItem, icon: const Icon(Icons.add), label: const Text("Add Item")),
            ),

            // Footer Totals
            Container(
              color: Colors.grey.shade200,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Sub Total"), Text(_subTotal.toStringAsFixed(2))]),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Total Tax"), Text(_totalTax.toStringAsFixed(2))]),
                  const Divider(),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text("Grand Total", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), 
                    Text(_grandTotal.toStringAsFixed(2), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))
                  ]),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _saveAndPrint, 
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1F3C88), foregroundColor: Colors.white),
                      child: const Text("SAVE & PRINT INVOICE"),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
