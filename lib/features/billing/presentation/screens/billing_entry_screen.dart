import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../data/models/invoice_model.dart';
import '../../../master/presentation/controllers/party_controller.dart';
import '../controllers/billing_controller.dart';

class BillingEntryScreen extends ConsumerStatefulWidget {
  const BillingEntryScreen({super.key});

  @override
  ConsumerState<BillingEntryScreen> createState() => _BillingEntryScreenState();
}

class _BillingEntryScreenState extends ConsumerState<BillingEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final DateTime _date = DateTime.now();
  String _type = "GST"; // GST, Non-GST, Memo
  int? _partyId; // For Credit
  final _customerCtrl = TextEditingController(); // For Memo
  final _amountCtrl = TextEditingController();
  final _invNumberCtrl = TextEditingController(); // Auto generated mostly, but editable

  @override
  void initState() {
    super.initState();
    _generateInvNumber();
  }

  void _generateInvNumber() {
    // Simple logic: INV-Random
    _invNumberCtrl.text = "INV-${Random().nextInt(99999)}";
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (_type == 'Memo' && _customerCtrl.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Customer Name required for Cash Memo")));
        return;
      }
      if (_type != 'Memo' && _partyId == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Select Party for Invoice")));
        return;
      }

      final invoice = InvoiceModel(
        date: _date,
        type: _type,
        partyId: _partyId,
        customerName: _customerCtrl.text,
        totalAmount: double.parse(_amountCtrl.text),
        invoiceNumber: _invNumberCtrl.text,
        subTotal: double.parse(_amountCtrl.text),
        totalTax: 0,
        roundOff: 0,
      );

      await ref.read(billingControllerProvider.notifier).createInvoice(invoice);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invoice Generated!")));
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final partiesAsync = ref.watch(partyListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Generate Bill / Invoice")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                decoration: BoxDecoration(color: Colors.indigo.shade50, borderRadius: BorderRadius.circular(8)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Inv No: ${_invNumberCtrl.text}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(DateFormat('dd-MMM-yyyy').format(_date)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Type
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: "Bill Type"),
                items: ["GST", "Non-GST", "Memo"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _type = v!),
              ),
              const SizedBox(height: 16),

              // Party Select (If not Memo)
              if (_type != 'Memo')
                partiesAsync.when(
                  data: (parties) => DropdownButtonFormField<int>(
                    initialValue: _partyId,
                    decoration: const InputDecoration(labelText: "Select Party (Credit/Customer)"),
                    items: parties.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                    onChanged: (v) => setState(() => _partyId = v),
                    validator: (v) => _type != 'Memo' && v == null ? "Required" : null,
                  ),
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Text("Error: $e"),
                ),

              // Customer Name (If Memo)
              if (_type == 'Memo')
                TextFormField(
                  controller: _customerCtrl,
                  decoration: const InputDecoration(labelText: "Customer Name"),
                  validator: (v) => _type == 'Memo' && v!.isEmpty ? "Required" : null,
                ),

              const SizedBox(height: 16),
              
              TextFormField(
                controller: _amountCtrl,
                decoration: const InputDecoration(labelText: "Bill Amount (₹)"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),

              const SizedBox(height: 30),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.print),
                  label: const Text("GENERATE & SAVE"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
