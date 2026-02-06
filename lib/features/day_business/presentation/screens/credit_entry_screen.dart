import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/party_model.dart';
import '../../../../data/models/employee_model.dart';
import '../../../master/presentation/controllers/party_controller.dart';
import '../../../master/presentation/controllers/employee_controller.dart';
import '../controllers/credit_sale_controller.dart';
import '../controllers/day_business_controller.dart';

class CreditEntryScreen extends ConsumerStatefulWidget {
  const CreditEntryScreen({super.key});

  @override
  ConsumerState<CreditEntryScreen> createState() => _CreditEntryScreenState();
}

class _CreditEntryScreenState extends ConsumerState<CreditEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _vehicleCtrl = TextEditingController();
  final _slipCtrl = TextEditingController();
  
  PartyModel? _selectedParty;
  EmployeeModel? _selectedEmployee;

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
       final shift = ref.read(currentShiftProvider).value;
       if (shift == null) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No Open Shift")));
         return;
       }

       await ref.read(creditSaleControllerProvider.notifier).addCreditSale(
         shiftId: shift.id!,
         party: _selectedParty!, // Pass full object
         amount: double.parse(_amountCtrl.text),
         vehicleNo: _vehicleCtrl.text,
         slipNo: _slipCtrl.text,
         details: "Credit Fuel", 
         employeeId: _selectedEmployee!.id!
       );

       if (mounted) {
         Navigator.pop(context);
       }
    }
  }

  @override
  Widget build(BuildContext context) {
    final partyAsync = ref.watch(partyListProvider);
    final employeeAsync = ref.watch(employeeListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Credit Sale Entry")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 1. Party (Mandatory)
              partyAsync.when(
                data: (list) => DropdownButtonFormField<PartyModel>(
                  decoration: const InputDecoration(labelText: "Select Party"),
                  items: list.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList(),
                  onChanged: (v) => setState(() => _selectedParty = v),
                  validator: (v) => v == null ? "Required" : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text("Error: $e"),
              ),
              const SizedBox(height: 12),
              
              // 2. Vehicle & Slip (Compact Row)
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _vehicleCtrl,
                      decoration: const InputDecoration(labelText: "Vehicle No"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _slipCtrl,
                      decoration: const InputDecoration(labelText: "Slip No"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 3. Amount & Employee
              TextFormField(
                controller: _amountCtrl,
                decoration: const InputDecoration(labelText: "Amount (₹)"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 12),
              
              employeeAsync.when(
                data: (list) => DropdownButtonFormField<EmployeeModel>(
                  decoration: const InputDecoration(labelText: "Fillman / Employee"),
                  items: list.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList(),
                  onChanged: (v) => setState(() => _selectedEmployee = v),
                  validator: (v) => v == null ? "Required" : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text("Error: $e"),
              ),

              const SizedBox(height: 30),
               SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text("SAVE CREDIT SALE"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
