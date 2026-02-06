import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../master/presentation/controllers/asset_controller.dart';
import '../../../master/presentation/controllers/product_controller.dart';

class StockReportScreen extends ConsumerWidget {
  const StockReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tanksAsync = ref.watch(tankListProvider);
    final productsAsync = ref.watch(productsProvider); // To get product names if needed

    return Scaffold(
      appBar: AppBar(title: const Text("Current Stock Levels")),
      body: tanksAsync.when(
        data: (tanks) {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tanks.length,
            itemBuilder: (context, index) {
              final tank = tanks[index];
              final percent = tank.capacity > 0 ? (tank.currentStock / tank.capacity) : 0.0;
              Color color = percent < 0.2 ? Colors.red : (percent < 0.5 ? Colors.orange : Colors.green);

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(tank.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          Text("${tank.currentStock.toStringAsFixed(0)} / ${tank.capacity.toStringAsFixed(0)} Ltr"),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: percent,
                        backgroundColor: Colors.grey.shade200,
                        color: color,
                        minHeight: 12,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      const SizedBox(height: 5),
                      Text("${(percent * 100).toStringAsFixed(1)}% Full", style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text("Error: $e")),
      ),
    );
  }
}
