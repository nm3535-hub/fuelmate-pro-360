import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/product_model.dart';
import '../../../../data/models/fuel_tank_model.dart';
import '../../../../data/models/nozzle_model.dart';
import '../controllers/asset_controller.dart';



class AssetMasterScreen extends ConsumerWidget {
  const AssetMasterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tanksAsync = ref.watch(tankListProvider);
    final nozzlesAsync = ref.watch(nozzleListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Asset Master (Tanks & Nozzles)"),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text("Add Tank", style: TextStyle(color: Colors.white)),
            onPressed: () => _showAddTankDialog(context, ref),
          ),
        ],
      ),
      body: tanksAsync.when(
        data: (tanks) {
          if (tanks.isEmpty) {
            return const Center(child: Text("No Tanks found. Add a Tank first."));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: tanks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final tank = tanks[index];
              return _TankCard(tank: tank, allNozzles: nozzlesAsync.value ?? []);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  void _showAddTankDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => const TankDialog(),
    );
  }
}

class _TankCard extends ConsumerWidget {
  final FuelTankModel tank;
  final List<NozzleModel> allNozzles;

  const _TankCard({required this.tank, required this.allNozzles});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tankNozzles = allNozzles.where((n) => n.tankId == tank.id).toList();

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.water_damage, size: 32, color: Colors.blueGrey),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tank.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text("Capacity: ${tank.capacity} Ltr • Current: ${tank.currentStock} Ltr"),
                      ],
                    ),
                  ],
                ),
                TextButton.icon(
                  icon: const Icon(Icons.link),
                  label: const Text("Assign Nozzle"),
                  onPressed: () => _showAssignNozzleDialog(context, ref, tank),
                ),
              ],
            ),
            const Divider(),
            if (tankNozzles.isEmpty)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text("No Nozzles attached.", style: TextStyle(color: Colors.grey)),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tankNozzles.map((nozzle) => Chip(
                  avatar: const Icon(Icons.local_gas_station, size: 16),
                  label: Text("${nozzle.name} (${nozzle.currentReading})"),
                  backgroundColor: Colors.blue.shade50,
                )).toList(),
              ),
          ],
        ),
      ),
    );
  }

  void _showAssignNozzleDialog(BuildContext context, WidgetRef ref, FuelTankModel tank) {
    showDialog(
      context: context,
      builder: (_) => AssignNozzleDialog(tank: tank),
    );
  }
}

class TankDialog extends ConsumerStatefulWidget {
  const TankDialog({super.key});

  @override
  ConsumerState<TankDialog> createState() => _TankDialogState();
}

class _TankDialogState extends ConsumerState<TankDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _capacityCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  
  // Pre-defined Products
  final List<Map<String, dynamic>> _preDefinedProducts = [
    {'name': 'Petrol (MS)', 'color': AppTheme.petrolColor, 'type': 'Fuel'},
    {'name': 'Diesel (HSD)', 'color': AppTheme.dieselColor, 'type': 'Fuel'},
    {'name': 'Power (Premium)', 'color': AppTheme.premiumPetrolColor, 'type': 'Fuel'},
    {'name': 'Turbo (Premium)', 'color': AppTheme.premiumDieselColor, 'type': 'Fuel'},
  ];

  int _selectedProductIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Tank"),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: "Tank Name (e.g., Tank 1)"),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                ),
                const SizedBox(height: 20),
                const Text("Select Product", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                
                SizedBox(
                  height: 120,
                  child: PageView.builder(
                    itemCount: _preDefinedProducts.length,
                    controller: PageController(viewportFraction: 0.8),
                    onPageChanged: (idx) => setState(() => _selectedProductIndex = idx),
                    itemBuilder: (context, index) {
                      final p = _preDefinedProducts[index];
                      final isSelected = _selectedProductIndex == index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        decoration: BoxDecoration(
                          color: p['color'],
                          borderRadius: BorderRadius.circular(12),
                          border: isSelected ? Border.all(color: Colors.black, width: 3) : null,
                          boxShadow: [
                            if (isSelected) BoxShadow(color: (p['color'] as Color).withOpacity(0.4), blurRadius: 10, spreadRadius: 2)
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          p['name'],
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _capacityCtrl,
                        decoration: const InputDecoration(labelText: "Capacity (Ltr)"),
                        keyboardType: TextInputType.number,
                        validator: (v) => v!.isEmpty ? "Required" : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _stockCtrl,
                        decoration: const InputDecoration(labelText: "Current Stock"),
                        keyboardType: TextInputType.number,
                        validator: (v) => v!.isEmpty ? "Required" : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final productData = _preDefinedProducts[_selectedProductIndex];
              
              final masterRepo = ref.read(masterRepositoryProvider);
              final existingProducts = await masterRepo.getProducts();
              
              var product = existingProducts.firstWhere(
                (p) => p.name == productData['name'], 
                orElse: () => ProductModel(id: -1, name: '', type: '', unit: '', currentPrice: 0),
              );

              int productId;
              if (product.id == -1) {
                productId = await masterRepo.addProduct(ProductModel(
                  name: productData['name'],
                  type: productData['type'],
                  unit: 'Ltr',
                  currentPrice: 100.0,
                ));
              } else {
                productId = product.id!;
              }

              await ref.read(assetControllerProvider.notifier).addTank(
                name: _nameCtrl.text,
                productId: productId,
                capacity: double.parse(_capacityCtrl.text),
                stock: double.parse(_stockCtrl.text),
              );
              if (context.mounted) Navigator.pop(context);
            }
          },
          child: const Text("Save Tank"),
        ),
      ],
    );
  }
}

class AssignNozzleDialog extends ConsumerStatefulWidget {
  final FuelTankModel tank;
  const AssignNozzleDialog({super.key, required this.tank});

  @override
  ConsumerState<AssignNozzleDialog> createState() => _AssignNozzleDialogState();
}

class _AssignNozzleDialogState extends ConsumerState<AssignNozzleDialog> {
  int? _selectedNozzleId;

  @override
  Widget build(BuildContext context) {
    // We need all nozzles to filter
    final nozzlesAsync = ref.watch(nozzleListProvider);

    return AlertDialog(
      title: Text("Assign Nozzle to ${widget.tank.name}"),
      content: nozzlesAsync.when(
        data: (allNozzles) {
          // Filter Logic:
          // 1. Must match Tank's Product
          // 2. Ideally, show unassigned ones first
          // For now, simpler: Show all with same Product
          
          final compatibleNozzles = allNozzles.where((n) {
             return n.productId == widget.tank.productId;
          }).toList();

          if (compatibleNozzles.isEmpty) {
            return const Text("No unassigned nozzles found for this product type.\n\nGo to MPD Master to create nozzles.");
          }

          return DropdownButtonFormField<int>(
             decoration: const InputDecoration(labelText: "Select Nozzle"),
             initialValue: _selectedNozzleId,
             items: compatibleNozzles.map((n) {
               // Show if it's already assigned
               final assignedText = n.tankId != null && n.tankId != 0 ? " (Currently: Tank ${n.tankId})" : " (Available)";
               return DropdownMenuItem(
                 value: n.id,
                 child: Text("${n.name}$assignedText"),
               );
             }).toList(),
             onChanged: (val) => setState(() => _selectedNozzleId = val),
          );
        },
        loading: () => const LinearProgressIndicator(),
        error: (e, _) => Text("Error: $e"),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(
          onPressed: _selectedNozzleId == null ? null : () async {
            await ref.read(assetControllerProvider.notifier).assignNozzle(
              nozzleId: _selectedNozzleId!,
              tankId: widget.tank.id!,
            );
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text("ASSIGN"),
        ),
      ],
    );
  }
}
