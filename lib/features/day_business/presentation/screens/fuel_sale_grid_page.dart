import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../controllers/day_business_controller.dart';
import '../controllers/fuel_sale_grid_controller.dart';

class FuelSaleGridPage extends ConsumerStatefulWidget {
  const FuelSaleGridPage({super.key});

  @override
  ConsumerState<FuelSaleGridPage> createState() => _FuelSaleGridPageState();
}

class _FuelSaleGridPageState extends ConsumerState<FuelSaleGridPage> {

  @override
  void initState() {
    super.initState();
    // Load data after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(fuelSaleGridProvider.notifier).loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final gridState = ref.watch(fuelSaleGridProvider);
    final shiftAsync = ref.watch(currentShiftProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Light bg
      body: Column(
        children: [
          // Header Actions
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Fuel Sales Entry", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                    shiftAsync.when(
                      data: (s) => Text(s != null ? "Shift #${s.id} - ${s.status}" : "No Active Shift", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      loading: () => const SizedBox(),
                      error: (_,__) => const Text("Error"),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: gridState.isLoading ? null : () => _save(context),
                  icon: const Icon(Icons.save),
                  label: const Text("SAVE ALL"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentColor,
                    foregroundColor: Colors.white,
                  ),
                )
              ],
            ),
          ),
          
          if (gridState.error != null)
            Container(color: Colors.red.shade100, padding: const EdgeInsets.all(8), width: double.infinity, child: Text(gridState.error!, style: TextStyle(color: Colors.red.shade900))),

          Expanded(
             child: gridState.isLoading 
                ? const Center(child: CircularProgressIndicator())
                : _buildDataTable(gridState),
          ),
        ],
      ),
    );
  }

  Widget _buildDataTable(FuelSaleGridState state) {
    if (state.rows.isEmpty) return const Center(child: Text("No Nozzles Configured"));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(AppTheme.primaryColor.withOpacity(0.05)),
            columnSpacing: 20,
            horizontalMargin: 20,
            columns: const [
              DataColumn(label: Text("Product", style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("Nozzle", style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("Opening", style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("Closing", style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("Test", style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("Sales", style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("Rate", style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("Amount", style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("Attendant", style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: state.rows.asMap().entries.map((entry) {
              final index = entry.key;
              final row = entry.value;
              return DataRow(cells: [
                DataCell(_buildProductBadge(row.product.name)),
                DataCell(Text(row.nozzle.name, style: const TextStyle(fontWeight: FontWeight.w500))),
                DataCell(Text(row.openingReading.toStringAsFixed(2))),
                DataCell(_buildEditableCell(row.closingCtrl, (v) => ref.read(fuelSaleGridProvider.notifier).updateClosing(index, v))),
                DataCell(_buildEditableCell(row.testCtrl, (v) => ref.read(fuelSaleGridProvider.notifier).updateTest(index, v))),
                DataCell(Text(row.saleQty.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(row.product.currentPrice.toStringAsFixed(2))),
                DataCell(Text("₹${row.amount.toStringAsFixed(2)}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold))),
                DataCell(_buildEmployeeDropdown(row.employeeId, state.employees, (v) => ref.read(fuelSaleGridProvider.notifier).updateEmployee(index, v))),
              ]);
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildProductBadge(String name) {
    Color color = Colors.grey;
    if (name.toUpperCase().contains("PETROL") || name.toUpperCase().contains("MS")) color = Colors.orange;
    if (name.toUpperCase().contains("DIESEL") || name.toUpperCase().contains("HSD")) color = Colors.blue;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4), border: Border.all(color: color.withOpacity(0.5))),
      child: Text(name, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildEditableCell(TextEditingController ctrl, Function(String) onChanged) {
    return Container(
      width: 100,
      height: 40,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        onChanged: onChanged,
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 0),
          border: OutlineInputBorder(),
        ),
        style: const TextStyle(fontSize: 13),
      ),
    );
  }

  Widget _buildEmployeeDropdown(int? selected, List employeeList, Function(int?) onChanged) {
    return DropdownButton<int>(
      value: selected,
      hint: const Text("Select"),
      underline: const SizedBox(),
      items: employeeList.map<DropdownMenuItem<int>>((e) {
        return DropdownMenuItem<int>(value: e.id, child: Text(e.name));
      }).toList(),
      onChanged: onChanged,
    );
  }

  Future<void> _save(BuildContext context) async {
    try {
      await ref.read(fuelSaleGridProvider.notifier).saveAll();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Saved Successfully!"), backgroundColor: Colors.green));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
    }
  }
}
