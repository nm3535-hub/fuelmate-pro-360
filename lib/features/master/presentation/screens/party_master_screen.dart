import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/party_controller.dart';

class PartyMasterScreen extends ConsumerWidget {
  const PartyMasterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partiesAsync = ref.watch(partyListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Party Master (Credit & Vendors)"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddDialog(context),
          ),
        ],
      ),
      body: partiesAsync.when(
        data: (parties) {
          if (parties.isEmpty) {
            return const Center(child: Text("No parties found. Add one!"));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: parties.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final party = parties[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: party.type == 'Customer' ? Colors.blue.shade100 : Colors.purple.shade100,
                    child: Icon(
                      party.type == 'Customer' ? Icons.person : Icons.business,
                      color: party.type == 'Customer' ? Colors.blue : Colors.purple,
                    ),
                  ),
                  title: Text(party.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${party.type} • ${party.mobile ?? 'No Mobile'}"),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "₹${party.currentBalance.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: party.currentBalance >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                      Text("Limit: ₹${party.limitAmount.toInt()}", style: const TextStyle(fontSize: 12)),
                    ],
                  ),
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
      builder: (_) => const PartyDialog(),
    );
  }
}

class PartyDialog extends ConsumerStatefulWidget {
  const PartyDialog({super.key});

  @override
  ConsumerState<PartyDialog> createState() => _PartyDialogState();
}

class _PartyDialogState extends ConsumerState<PartyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _limitCtrl = TextEditingController(text: "0");
  final _balanceCtrl = TextEditingController(text: "0");
  
  String _type = 'Customer';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Party"),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: "Party Name"),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: "Type"),
                items: ['Customer', 'Vendor', 'Both']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _type = v!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _mobileCtrl,
                decoration: const InputDecoration(labelText: "Mobile Number"),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                   Expanded(
                    child: TextFormField(
                      controller: _limitCtrl,
                      decoration: const InputDecoration(labelText: "Credit Limit (₹)"),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                   Expanded(
                    child: TextFormField(
                      controller: _balanceCtrl,
                      decoration: const InputDecoration(
                        labelText: "Opening Bal (₹)",
                        helperText: "+ve for Due, -ve for Advance",
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              await ref.read(partyControllerProvider.notifier).addParty(
                name: _nameCtrl.text,
                type: _type,
                mobile: _mobileCtrl.text,
                limit: double.parse(_limitCtrl.text),
                openingBalance: double.parse(_balanceCtrl.text),
              );
              if (context.mounted) Navigator.pop(context);
            }
          },
          child: const Text("Save"),
        ),
      ],
    );
  }
}
