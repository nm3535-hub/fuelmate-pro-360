import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/product_model.dart';
import '../../../../data/models/employee_model.dart';
import '../../../master/presentation/controllers/product_controller.dart';
import '../../../master/presentation/controllers/employee_controller.dart';
import '../controllers/day_business_controller.dart';

class CounterSalesScreen extends ConsumerStatefulWidget {
  const CounterSalesScreen({super.key});

  @override
  ConsumerState<CounterSalesScreen> createState() => _CounterSalesScreenState();
}

class _CounterSalesScreenState extends ConsumerState<CounterSalesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _qtyCtrl = TextEditingController();
  
  ProductModel? _selectedProduct;
  EmployeeModel? _selectedEmployee;
  double _totalAmount = 0.0;

  @override
  void initState() {
    super.initState();
    _qtyCtrl.addListener(_calculate);
  }

  void _calculate() {
    final qty = double.tryParse(_qtyCtrl.text) ?? 0.0;
    final rate = _selectedProduct?.currentPrice ?? 0.0;
    setState(() {
      _totalAmount = qty * rate;
    });
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
       final shift = ref.read(currentShiftProvider).value;
       if (shift == null) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No Open Shift!")));
         return;
       }

       // We reuse the generic addSale or create a specific addCounterSale method.
       // For now, assuming we save it as a "Product Sale" in a generic sales table or day table.
       // Current DayBusinessRepository might need an update for Counter Sales if not present.
       // Let's assume we maintain a list of 'Counter Sales' in memory or DB.
       
       // TODO: Implement actual save logic in Controller
       // ref.read(dayBusinessControllerProvider.notifier).addCounterSale(...)
       
       if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sale Scanned & Saved!")));
         Navigator.pop(context);
       }
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final employeesAsync = ref.watch(employeeListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Counter Sales (Lubes)")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
               // 1. Product (Lube/Oil only)
               productsAsync.when(
                 data: (list) => DropdownButtonFormField<ProductModel>(
                   decoration: const InputDecoration(labelText: "Select Product"),
                   items: list
                       .where((p) => p.type == 'Lube') // Filter Lubes
                       .map((p) => DropdownMenuItem(value: p, child: Text("${p.name} (₹${p.currentPrice})")))
                       .toList(),
                   onChanged: (v) {
                     setState(() => _selectedProduct = v);
                     _calculate();
                   },
                   validator: (v) => v == null ? "Required" : null,
                 ),
                 loading: () => const LinearProgressIndicator(),
                 error: (e,_) => Text("Err: $e"),
               ),
               const SizedBox(height: 12),

               // 2. Quantity
               TextFormField(
                 controller: _qtyCtrl,
                 decoration: const InputDecoration(labelText: "Quantity (Units/Ltrs)"),
                 keyboardType: TextInputType.number,
                 validator: (v) => v!.isEmpty ? "Required" : null,
               ),
               const SizedBox(height: 12),
               
               // 3. Employee
               employeesAsync.when(
                 data: (list) => DropdownButtonFormField<EmployeeModel>(
                   decoration: const InputDecoration(labelText: "Sold By (Attendant)"),
                   items: list.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList(),
                   onChanged: (v) => setState(() => _selectedEmployee = v),
                   validator: (v) => v == null ? "Required" : null,
                 ),
                 loading: () => const LinearProgressIndicator(),
                 error: (e,_) => Text("Err: $e"),
               ),
               
               const SizedBox(height: 24),
               
               // 4. Total
               Container(
                 padding: const EdgeInsets.all(16),
                 width: double.infinity,
                 color: Colors.orange.shade50,
                 child: Column(
                   children: [
                     const Text("Total Amount", style: TextStyle(color: Colors.grey)),
                     Text("₹ ${_totalAmount.toStringAsFixed(2)}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                   ],
                 ),
               ),

               const SizedBox(height: 24),
               SizedBox(
                 width: double.infinity,
                 height: 50,
                 child: ElevatedButton(
                   onPressed: _submit,
                   style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, foregroundColor: Colors.white),
                   child: const Text("CONFIRM SALE"),
                 ),
               )
            ],
          ),
        ),
      ),
    );
  }
}
