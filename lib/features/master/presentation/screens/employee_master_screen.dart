import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/employee_controller.dart';

class EmployeeMasterScreen extends ConsumerWidget {
  const EmployeeMasterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employeesAsync = ref.watch(employeeListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("DSM / Attendant Master"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Add New DSM",
            onPressed: () => _showAddDialog(context),
          ),
        ],
      ),
      body: employeesAsync.when(
        data: (employees) {
          if (employees.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                   const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                   const SizedBox(height: 16),
                   const Text("No Attendants Found", style: TextStyle(fontSize: 18, color: Colors.grey)),
                   const SizedBox(height: 8),
                   ElevatedButton.icon(
                     onPressed: () => _showAddDialog(context),
                     icon: const Icon(Icons.add),
                     label: const Text("Add First DSM"),
                   )
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: employees.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final emp = employees[index];
              return Card(
                elevation: 2,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: emp.isActive ? Colors.blue.shade100 : Colors.grey.shade200,
                    child: Icon(Icons.person, color: emp.isActive ? Colors.blue.shade800 : Colors.grey),
                  ),
                  title: Text(emp.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${emp.role} • ${emp.mobile ?? 'No Mobile'}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                       if (!emp.isActive)
                         const Chip(label: Text("Inactive", style: TextStyle(fontSize: 10))),
                       const SizedBox(width: 8),
                       const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                    ],
                  ),
                  onTap: () {
                     // Edit or Toggle Active Status
                     // For now just show details or edit dialog
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const EmployeeDialog(),
    );
  }
}

class EmployeeDialog extends ConsumerStatefulWidget {
  const EmployeeDialog({super.key});

  @override
  ConsumerState<EmployeeDialog> createState() => _EmployeeDialogState();
}

class _EmployeeDialogState extends ConsumerState<EmployeeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  String _role = 'DSM';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add New DSM / Attendant"),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: "Full Name",
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder()
              ),
              validator: (v) => v!.isEmpty ? "Required" : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _mobileCtrl,
              decoration: const InputDecoration(
                labelText: "Mobile Number",
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder()
              ),
              keyboardType: TextInputType.phone,
              validator: (v) => v!.isEmpty ? "Required for DSM" : null, // Enforcing Mobile as per request
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _role,
              decoration: const InputDecoration(
                labelText: "Role",
                border: OutlineInputBorder()
              ),
              items: ['DSM', 'Operator'] // Restricted Roles
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _role = v!),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              await ref.read(employeeControllerProvider.notifier).addEmployee(
                name: _nameCtrl.text,
                mobile: _mobileCtrl.text,
                role: _role,
              );
              if (context.mounted) Navigator.pop(context);
            }
          },
          child: const Text("Save Attendant"),
        ),
      ],
    );
  }
}
