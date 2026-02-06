import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/mpd_controller.dart';
import '../controllers/product_controller.dart';

class MpdMasterScreen extends ConsumerStatefulWidget {
  const MpdMasterScreen({super.key});

  @override
  ConsumerState<MpdMasterScreen> createState() => _MpdMasterScreenState();
}

class _MpdMasterScreenState extends ConsumerState<MpdMasterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      await ref.read(mpdControllerProvider.notifier).addMpd(
            _nameCtrl.text,
            _codeCtrl.text,
          );
      if (mounted) {
        _nameCtrl.clear();
        _codeCtrl.clear();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("MPD Added Successfully")));
        Navigator.pop(context); // Close Dialog
      }
    }
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add New Dispenser (MPD)"),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: "MPD Name (e.g. MPD-1)"),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _codeCtrl,
                decoration: const InputDecoration(labelText: "Code / Serial No"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(onPressed: _submit, child: const Text("SAVE")),
        ],
      ),
    );
  }

  Future<void> _confirmDisable(dynamic item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Disable MPD?"),
        content: const Text(
            "Disabling this MPD will also disable all linked Nozzles.\n\n"
            "Past sales data will remain SAFE, but this MPD will not appear in future operations."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("CANCEL")),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("DISABLE", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(mpdControllerProvider.notifier).disableMpd(item.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("MPD Disabled Successfully")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final listAsync = ref.watch(mpdListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("MPD Master")),
      body: listAsync.when(
        data: (list) {
          if (list.isEmpty) return const Center(child: Text("No MPDs Found. Add one!"));
          
          final activeList = list.where((m) => m.isActive).toList();
          
          if (activeList.isEmpty) return const Center(child: Text("No Active MPDs Found."));

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: activeList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = activeList[index];
              return Card(
                elevation: 2,
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.charging_station)),
                  title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Code: ${item.code ?? '-'}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                       IconButton(
                        icon: const Icon(Icons.add_circle_outline, color: Colors.blue),
                        tooltip: "Add Nozzle",
                        onPressed: () => _showAddNozzleDialog(item.id!),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        tooltip: "Disable MPD",
                        onPressed: () => _confirmDisable(item),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text("Error: $e")),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  void _showAddNozzleDialog(int mpdId) {
     showDialog(
      context: context,
      builder: (_) => NozzleCreationDialog(mpdId: mpdId),
     );
  }
}

class NozzleCreationDialog extends ConsumerStatefulWidget {
  final int mpdId;
  const NozzleCreationDialog({super.key, required this.mpdId});

  @override
  ConsumerState<NozzleCreationDialog> createState() => _NozzleCreationDialogState();
}

class _NozzleCreationDialogState extends ConsumerState<NozzleCreationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _readingCtrl = TextEditingController();
  int? _selectedProductId;

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);

    return AlertDialog(
      title: const Text("Add Nozzle to MPD"),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: "Nozzle Name (e.g. N1, A1)"),
              validator: (v) => v!.isEmpty ? "Required" : null,
            ),
            const SizedBox(height: 10),
            
            // Product Dropdown
            productsAsync.when(
              data: (products) => DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: "Select Fuel Product"),
                items: products.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                onChanged: (val) => setState(() => _selectedProductId = val),
                validator: (v) => v == null ? "Required" : null,
              ),
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text("Error loading products: $e"),
            ),
            
            const SizedBox(height: 10),
            TextFormField(
              controller: _readingCtrl,
              decoration: const InputDecoration(labelText: "Initial Reading"),
              keyboardType: TextInputType.number,
              validator: (v) => v!.isEmpty ? "Required" : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
               await ref.read(mpdControllerProvider.notifier).addNozzle(
                 name: _nameCtrl.text,
                 mpdId: widget.mpdId,
                 productId: _selectedProductId!,
                 currentReading: double.tryParse(_readingCtrl.text) ?? 0,
               );
               if (context.mounted) Navigator.pop(context);
            }
          }, 
          child: const Text("SAVE NOZZLE")
        ),
      ],
    );
  }
}
