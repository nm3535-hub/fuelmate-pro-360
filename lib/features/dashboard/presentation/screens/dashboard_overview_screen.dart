import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../widgets/dashboard_widgets.dart';
import '../../../../data/models/fuel_tank_model.dart';
import '../../../../data/models/product_model.dart';
import '../../../../core/theme/app_theme.dart';

// Providers
final dashboardStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dayBusinessRepositoryProvider);
  final sales30 = await repo.getLast30DaysSales();
  final today = await repo.getTodayStats();
  
  return {
    'sales30': sales30,
    'today': today,
  };
});

final tanksWithProductProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final masterRepo = ref.watch(masterRepositoryProvider);
  final tanks = await masterRepo.getTanks();
  final products = await masterRepo.getProducts();
  
  return tanks.map((tank) {
    final product = products.firstWhere((p) => p.id == tank.productId, orElse: () => ProductModel(id: -1, name: 'Unknown', type: '', unit: '', currentPrice: 0));
    return {'tank': tank, 'product': product};
  }).toList();
});


class DashboardOverviewScreen extends ConsumerWidget {
  const DashboardOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final tanksAsync = ref.watch(tanksWithProductProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. TANK MONITORING SECTION
          const Text("Live Tank Status", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
          const SizedBox(height: 12),
          SizedBox(
            height: 110,
            child: tanksAsync.when(
              data: (items) {
                if (items.isEmpty) return const Text("No Tanks Configured");
                return ListView(
                  scrollDirection: Axis.horizontal,
                  children: items.map((item) {
                     return TankMonitorWidget(
                       tank: item['tank'] as FuelTankModel,
                       product: item['product'] as ProductModel,
                     );
                  }).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text("Error: $e"),
            ),
          ),
          
          const SizedBox(height: 32),

          // 2. CHARTS ROW
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Payment Distribution
              Expanded(
                flex: 4,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Today's Collection", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      statsAsync.when(
                        data: (data) {
                           final todayStats = data['today'] as Map<String, dynamic>;
                           final paymentMode = todayStats['paymentMode'] as Map<String, double>;
                           return PaymentDonutChart(data: paymentMode);
                        },
                        loading: () => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
                        error: (e, _) => const Text("Error loading stats"),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 24),
              // Sales Trend
              Expanded(
                flex: 6,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       const Text("Sales Trend (30 Days)", style: TextStyle(fontWeight: FontWeight.bold)),
                       const SizedBox(height: 20),
                       statsAsync.when(
                        data: (data) {
                           final sales = data['sales30'] as List<double>;
                           return SalesTrendChart(salesData: sales);
                        },
                        loading: () => const SizedBox(height: 100, child: Center(child: CircularProgressIndicator())),
                        error: (e, _) => const Text("Error loading trends"),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // 3. STICKY NOTES & ALERTS
          const Text("Quick Notes", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          // Placeholder for sticky note
          Container(
             height: 100,
             width: double.infinity,
             padding: const EdgeInsets.all(12),
             decoration: BoxDecoration(color: Colors.yellow.shade100, borderRadius: BorderRadius.circular(12)),
             child: const Text("Shift A closed with shortage. Please check.", style: TextStyle(fontStyle: FontStyle.italic)),
          )
        ],
      ),
    );
  }
}
