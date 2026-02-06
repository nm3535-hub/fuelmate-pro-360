import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../data/models/purchase_model.dart';
import '../../../master/presentation/controllers/product_controller.dart';
import '../../../master/presentation/controllers/party_controller.dart';
import '../controllers/purchase_controller.dart';

class PurchaseEntryScreen extends ConsumerStatefulWidget {
  const PurchaseEntryScreen({super.key});

  @override
  ConsumerState<PurchaseEntryScreen> createState() => _PurchaseEntryScreenState();
}

class _PurchaseEntryScreenState extends ConsumerState<PurchaseEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Fields
  DateTime _selectedDate = DateTime.now();
  String _type = "Fuel"; // Fuel, Lube, Asset
  int? _vendorId;
  int? _productId;
  
  final _invoiceCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _rateCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _qtyCtrl.addListener(_calculateAmount);
    _rateCtrl.addListener(_calculateAmount);
  }

  void _calculateAmount() {
    final qty = double.tryParse(_qtyCtrl.text) ?? 0;
    final rate = double.tryParse(_rateCtrl.text) ?? 0;
    if (qty > 0 && rate > 0) {
      _amountCtrl.text = (qty * rate).toStringAsFixed(2);
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _selectedDate = d);
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      final purchase = PurchaseModel(
        date: _selectedDate,
        type: _type,
        vendorId: _vendorId,
        productId: _productId,
        quantity: double.tryParse(_qtyCtrl.text) ?? 0,
        rate: double.tryParse(_rateCtrl.text) ?? 0,
        amount: double.parse(_amountCtrl.text),
        invoiceNo: _invoiceCtrl.text,
        description: _descCtrl.text,
        isAsset: _type == "Asset",
      );

      await ref.read(purchaseControllerProvider.notifier).addPurchase(purchase);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Purchase Saved!")));
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final partiesAsync = ref.watch(partyListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("New Purchase Entry")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header (Date & Type)
              Row(
                children: [
                   Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: "Date", prefixIcon: Icon(Icons.calendar_today)),
                        child: Text(DateFormat('dd-MMM-yyyy').format(_selectedDate)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _type,
                      decoration: const InputDecoration(labelText: "Purchase Type"),
                      items: ["Fuel", "Lube", "Asset"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setState(() {
                        _type = v!; 
                        _productId = null; // Reset product on type change
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 2. Vendor selection
              partiesAsync.when(
                data: (parties) => DropdownButtonFormField<int>(
                  initialValue: _vendorId,
                  decoration: const InputDecoration(labelText: "Vendor / Supplier"),
                  items: parties
                      .where((p) => p.type == 'Vendor' || p.type == "Both") // Filter Vendors
                      .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _vendorId = v),
                  validator: (v) => v == null ? "Required" : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text("Error: $e"),
              ),
              const SizedBox(height: 16),
              
              // 3. Product Selection (If Fuel/Lube)
              if (_type != "Asset")
                productsAsync.when(
                  data: (products) => DropdownButtonFormField<int>(
                    initialValue: _productId,
                    decoration: const InputDecoration(labelText: "Product"),
                    items: products
                        .where((p) => p.type == _type)
                        .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                        .toList(),
                    onChanged: (v) => setState(() => _productId = v),
                    validator: (v) => v == null ? "Required" : null,
                  ),
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Text("Error: $e"),
                ),

              const SizedBox(height: 16),

              // 4. Details
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _qtyCtrl,
                      decoration: const InputDecoration(labelText: "Quantity"),
                      keyboardType: TextInputType.number,
                      validator: (v) => (_type != "Asset" && (v == null || v.isEmpty)) ? "Required" : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _rateCtrl,
                      decoration: const InputDecoration(labelText: "Rate"),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _amountCtrl,
                      decoration: const InputDecoration(labelText: "Total Amount"),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _invoiceCtrl,
                decoration: const InputDecoration(labelText: "Invoice / Bill Number"),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: "Description / Remarks"),
                maxLines: 2,
              ),
              
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                  child: const Text("SAVE PURCHASE"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
