import 'package:flutter/material.dart';
import '../../../data/models/dip_data_model.dart';
import '../../../data/services/dip_density_service.dart';

class DensityRegisterScreen extends StatefulWidget {
  const DensityRegisterScreen({super.key});

  @override
  State<DensityRegisterScreen> createState() => _DensityRegisterScreenState();
}

class _DensityRegisterScreenState extends State<DensityRegisterScreen> {
  final DipDensityService _service = DipDensityService();
  late Future<List<DipDataModel>> _futureHistory;

  @override
  void initState() {
    super.initState();
    _futureHistory = _service.getRecentHistory(limit: 100);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dip & Density Register'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _futureHistory = _service.getRecentHistory(limit: 100);
              });
            },
          )
        ],
      ),
      body: FutureBuilder<List<DipDataModel>>(
        future: _futureHistory,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return const Center(child: Text('No History Found'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (ctx, i) => const Divider(),
            itemBuilder: (context, index) {
              final item = list[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getProductColor(item.productName).withOpacity(0.1),
                  child: Icon(Icons.water_drop, color: _getProductColor(item.productName)),
                ),
                title: Text('${item.tankName} - ${item.dipMm}mm'),
                subtitle: Text(
                  'Vol: ${item.volumeCorrected.toStringAsFixed(0)}L | Den: ${item.density15c.toStringAsFixed(1)} | Temp: ${item.tempC}°C\n${item.date.toString().split('.')[0]}',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: Chip(
                  label: Text('${item.volumeCorrected.toStringAsFixed(0)} L', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  backgroundColor: Colors.blue.shade50,
                ),
              );
            },
          );
        },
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