import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/providers/auth_provider.dart';
import '../../controllers/dip_density_controller.dart';

class DipDensityScreen extends ConsumerStatefulWidget {
  const DipDensityScreen({super.key});

  @override
  ConsumerState<DipDensityScreen> createState() => _DipDensityScreenState();
}

class _DipDensityScreenState extends ConsumerState<DipDensityScreen> {
  @override
  Widget build(BuildContext context) {
    final dipState = ref.watch(dipDensityControllerProvider);
    final user = ref.watch(authProvider); // Assuming authProvider gives current user

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Dip & Density Entry'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'History',
            onPressed: () {
              // TODO: Navigate to History
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: dipState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
        data: (entries) {
          if (entries.isEmpty) {
            return const Center(child: Text('No Tanks Configured'));
          }
          return Column(
            children: [
              // Header Info
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: Colors.blue.shade50,
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 20, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(
                      'Enter Dip and Density for all tanks. Volume and Correction Factors are calculated automatically based on ASTM 53B.',
                      style: TextStyle(color: Colors.blue.shade900, fontSize: 13),
                    ),
                    const Spacer(),
                    Text(
                      'Date: ${DateTime.now().toString().split(' ')[0]}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              
              const Divider(height: 1),

              // Data Table
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.grey.shade200,
                    ),
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
                      columnSpacing: 24,
                      dataRowMinHeight: 60,
                      dataRowMaxHeight: 60,
                      border: TableBorder.all(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(8)),
                      columns: const [
                        DataColumn(label: Text('Tank Name', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Product', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Dip (mm)', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Temp (°C)', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Density (Obs)', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Density (15°C)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green))),
                        DataColumn(label: Text('Volume (Obs)', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Vol (Corrected)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
                      ],
                      rows: entries.map((entry) {
                        return DataRow(
                          color: WidgetStateProperty.resolveWith<Color?>((states) {
                            return entry.isDirty ? Colors.blue.withValues(alpha: 0.02) : null;
                          }),
                          cells: [
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.local_gas_station, size: 16, color: Colors.grey.shade600),
                                  const SizedBox(width: 8),
                                  Text(entry.tankName, style: const TextStyle(fontWeight: FontWeight.w500)),
                                ],
                              )
                            ),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getProductColor(entry.productName).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: _getProductColor(entry.productName).withValues(alpha: 0.3)),
                                ),
                                child: Text(
                                  entry.productName,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _getProductColor(entry.productName),
                                    fontWeight: FontWeight.bold
                                  ),
                                ),
                              )
                            ),
                            DataCell(_buildTableInput(
                              initialValue: entry.dipInput,
                              onChanged: (val) => ref.read(dipDensityControllerProvider.notifier).updateEntry(entry.tankId, dip: val),
                            )),
                            DataCell(_buildTableInput(
                              initialValue: entry.tempInput,
                              onChanged: (val) => ref.read(dipDensityControllerProvider.notifier).updateEntry(entry.tankId, temp: val),
                            )),
                            DataCell(_buildTableInput(
                              initialValue: entry.densityInput,
                              onChanged: (val) => ref.read(dipDensityControllerProvider.notifier).updateEntry(entry.tankId, density: val),
                            )),
                            DataCell(Text(
                              entry.density15C > 0 ? entry.density15C.toStringAsFixed(1) : '-',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                            )),
                             DataCell(Text(
                              entry.observedVolume > 0 ? entry.observedVolume.toStringAsFixed(0) : '-',
                            )),
                             DataCell(Text(
                              entry.correctedVolume > 0 ? entry.correctedVolume.toStringAsFixed(0) : '-',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                            )),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),

              // Bottom Action Bar
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                     OutlinedButton(
                      onPressed: () {
                         // Reset / Cancel
                      },
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final success = await ref.read(dipDensityControllerProvider.notifier).saveAllEntries(user?.id ?? 1); // Default to Admin ID 1 if null
                        
                        if (!context.mounted) return;

                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Dip Data Saved Successfully'), backgroundColor: Colors.green),
                          );
                        } else {
                           ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please enter valid data for at least one tank'), backgroundColor: Colors.orange),
                          );
                        }
                      },
                      icon: const Icon(Icons.save),
                      label: const Text('Save All Entries'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTableInput({required String initialValue, required Function(String) onChanged}) {
    return Container(
      width: 100,
      height: 40,
      alignment: Alignment.center,
      child: TextFormField(
        initialValue: initialValue,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey.shade400)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey.shade300)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Colors.blue, width: 1.5)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Color _getProductColor(String productName) {
    final lower = productName.toLowerCase();
    if (lower.contains('petrol') || lower.contains('ms') || lower.contains('xp')) return Colors.orange;
    if (lower.contains('diesel') || lower.contains('hsd')) return Colors.blue.shade800;
    return Colors.grey;
  }
}