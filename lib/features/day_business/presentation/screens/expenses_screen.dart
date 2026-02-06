import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/employee_model.dart';
import '../../../master/presentation/controllers/employee_controller.dart';
import '../controllers/day_business_controller.dart';
import '../controllers/expense_controller.dart';

class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _amountCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  
  String _category = "Pump Expense";
  EmployeeModel? _selectedEmployee;

  final List<String> _categories = ["Pump Expense", "Tea/Coffee", "Stationery", "Lorry Expense", "Salary Advance", "Other"];

  @override
  Widget build(BuildContext context) {
    final shiftAsync = ref.watch(currentShiftProvider);
    final employeesAsync = ref.watch(employeeListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Expense Entry")),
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
                      const Text("💸 Expense Voucher", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown)),
                      const Divider(),
                      const SizedBox(height: 20),

                      // 1. Category
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        decoration: const InputDecoration(labelText: "Category"),
                        items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (val) => setState(() => _category = val!),
                      ),
                      const SizedBox(height: 16),
                      
                      // 2. Amount & Description
                      TextFormField(
                        controller: _amountCtrl,
                        decoration: const InputDecoration(labelText: "Amount (₹)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.currency_rupee)),
                        keyboardType: TextInputType.number,
                        validator: (v) => (v == null || v.isEmpty) ? "Required" : null,
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _descriptionCtrl,
                        decoration: const InputDecoration(labelText: "Description / Reason", border: OutlineInputBorder()),
                        maxLines: 2,
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // 3. Employee
                       if (employeesAsync.hasValue)
                         DropdownButtonFormField<EmployeeModel>(
                          initialValue: _selectedEmployee,
                          decoration: const InputDecoration(labelText: "Employee (Who spent?)"),
                          items: employeesAsync.value!.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList(),
                          onChanged: (val) => setState(() => _selectedEmployee = val),
                          validator: (v) => v == null ? "Required" : null,
                        ),

                      const SizedBox(height: 30),
                      
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.brown[600], foregroundColor: Colors.white),
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              await ref.read(expenseControllerProvider.notifier).addExpense(
                                shiftId: shift.id!,
                                category: _category,
                                amount: double.parse(_amountCtrl.text),
                                employeeId: _selectedEmployee!.id!,
                                description: _descriptionCtrl.text,
                              );
                              
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Expense Saved Successfully!")));
                                Navigator.pop(context);
                              }
                            }
                          },
                          child: const Text("SAVE EXPENSE"),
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
