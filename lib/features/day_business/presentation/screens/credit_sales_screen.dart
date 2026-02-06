import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/party_model.dart';
import '../../../../data/models/employee_model.dart';
import '../../../master/presentation/controllers/party_controller.dart';
import '../../../master/presentation/controllers/employee_controller.dart';
import '../controllers/day_business_controller.dart';
import '../controllers/credit_sale_controller.dart';

class CreditSalesScreen extends ConsumerStatefulWidget {
  const CreditSalesScreen({super.key});

  @override
  ConsumerState<CreditSalesScreen> createState() => _CreditSalesScreenState();
}

class _CreditSalesScreenState extends ConsumerState<CreditSalesScreen> {
  final _formKey = GlobalKey<FormState>();
  
  PartyModel? _selectedParty;
  EmployeeModel? _selectedEmployee;
  
  final _amountCtrl = TextEditingController();
  final _vehicleCtrl = TextEditingController();
  final _slipCtrl = TextEditingController();
  final _detailsCtrl = TextEditingController(); // e.g., "50L Diesel"

  @override
  Widget build(BuildContext context) {
    final shiftAsync = ref.watch(currentShiftProvider);
    final partiesAsync = ref.watch(partyListProvider); // All parties
    final employeesAsync = ref.watch(employeeListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Credit Sale Entry")),
      body: shiftAsync.when(
        data: (shift) {
          if (shift == null || shift.status != 'Open') {
            return const Center(child: Text("No Open Shift found!"));
          }

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("📝 Credit / Udhaar Entry", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.purple)),
                      const Divider(),
                      const SizedBox(height: 20),

                      // 1. Select Party
                      if (partiesAsync.hasValue)
                        DropdownButtonFormField<PartyModel>(
                          initialValue: _selectedParty,
                          decoration: const InputDecoration(labelText: "Select Customer"),
                          items: partiesAsync.value!
                              .where((p) => p.type == 'Customer' || p.type == 'Both')
                              .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                              .toList(),
                          onChanged: (val) {
                             setState(() => _selectedParty = val);
                          },
                          validator: (v) => v == null ? "Required" : null,
                        )
                      else
                         const LinearProgressIndicator(),

                      if (_selectedParty != null)
                         Padding(
                           padding: const EdgeInsets.only(top: 8.0),
                           child: Text(
                             "Balance: ₹${_selectedParty!.currentBalance.toStringAsFixed(2)} | Limit: ₹${_selectedParty!.limitAmount}",
                             style: TextStyle(
                               color: _selectedParty!.currentBalance > _selectedParty!.limitAmount ? Colors.red : Colors.green[700],
                               fontWeight: FontWeight.bold
                             ),
                           ),
                         ),

                      const SizedBox(height: 20),
                      
                      // 2. Amount & Details
                      TextFormField(
                        controller: _amountCtrl,
                        decoration: const InputDecoration(labelText: "Amount (₹)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.currency_rupee)),
                        keyboardType: TextInputType.number,
                        validator: (v) => (v == null || v.isEmpty) ? "Required" : null,
                      ),
                      const SizedBox(height: 16),
                      
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _vehicleCtrl,
                              decoration: const InputDecoration(labelText: "Vehicle No (Optional)", border: OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _slipCtrl,
                              decoration: const InputDecoration(labelText: "Slip No (Optional)", border: OutlineInputBorder()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _detailsCtrl,
                        decoration: const InputDecoration(labelText: "Item Details (e.g. 10L Petrol)", border: OutlineInputBorder()),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // 3. Employee
                       if (employeesAsync.hasValue)
                         DropdownButtonFormField<EmployeeModel>(
                          initialValue: _selectedEmployee,
                          decoration: const InputDecoration(labelText: "Pump Attendant"),
                          items: employeesAsync.value!.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList(),
                          onChanged: (val) => setState(() => _selectedEmployee = val),
                          validator: (v) => v == null ? "Required" : null,
                        ),

                      const SizedBox(height: 30),
                      
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.purple[800], foregroundColor: Colors.white),
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              try {
                                await ref.read(creditSaleControllerProvider.notifier).addCreditSale(
                                  shiftId: shift.id!,
                                  party: _selectedParty!,
                                  amount: double.parse(_amountCtrl.text),
                                  employeeId: _selectedEmployee!.id!,
                                  vehicleNo: _vehicleCtrl.text,
                                  slipNo: _slipCtrl.text,
                                  details: _detailsCtrl.text,
                                );
                                
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Credit Sale Saved!")));
                                  Navigator.pop(context);
                                }
                              } catch (e) {
                                if (context.mounted) {
                                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
                                }
                              }
                            }
                          },
                          child: const Text("SAVE CREDIT ENTRY"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Error: $err")),
      ),
    );
  }
}
