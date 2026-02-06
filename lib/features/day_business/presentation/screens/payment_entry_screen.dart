import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/employee_model.dart';
import '../../../master/presentation/controllers/employee_controller.dart';
// Note: We need a payment controller or generic DayBusiness Controller? 
// For now, let's assume we implement logic in DayBusinessController.

class PaymentEntryScreen extends ConsumerStatefulWidget {
  const PaymentEntryScreen({super.key});

  @override
  ConsumerState<PaymentEntryScreen> createState() => _PaymentEntryScreenState();
}

class _PaymentEntryScreenState extends ConsumerState<PaymentEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  String _mode = "Cash";
  EmployeeModel? _selectedEmployee;

  @override
  Widget build(BuildContext context) {
    final employeesAsync = ref.watch(employeeListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Payment / Collection")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 1. Employee (Mandatory)
              employeesAsync.when(
                data: (list) => DropdownButtonFormField<EmployeeModel>(
                  initialValue: _selectedEmployee,
                  decoration: const InputDecoration(labelText: "Collected By (Employee)"),
                  items: list.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList(),
                  onChanged: (v) => setState(() => _selectedEmployee = v),
                  validator: (v) => v == null ? "Required" : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text("Error: $e"),
              ),
              const SizedBox(height: 16),

              // 2. Mode
              DropdownButtonFormField<String>(
                initialValue: _mode,
                decoration: const InputDecoration(labelText: "Payment Mode"),
                items: ["Cash", "UPI", "Card", "Cheque"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _mode = v!),
              ),
              const SizedBox(height: 16),

              // 3. Amount
              TextFormField(
                controller: _amountCtrl,
                decoration: const InputDecoration(labelText: "Amount", suffixText: "INR"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),

              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      // Save Logic TODO: DayBusinessController.addCollection
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Payment Saved")));
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("SAVE COLLECTION"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
