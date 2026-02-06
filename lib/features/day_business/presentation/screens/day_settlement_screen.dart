import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../domain/logic/stock_logic.dart';
import '../controllers/day_business_controller.dart';

// Provider for Stock Logic
final stockLogicProvider = Provider<StockLogic>((ref) {
  return StockLogic(
    ref.watch(masterRepositoryProvider),
    ref.watch(dayBusinessRepositoryProvider),
  );
});

// Provider to fetch verification data
final settlementDataProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final shift = await ref.watch(currentShiftProvider.future);
  if (shift == null) throw Exception("No Shift");

  final logic = ref.watch(stockLogicProvider);
  final sales = await ref.watch(dayBusinessRepositoryProvider).getSalesByShift(shift.id!);
  // Calculate Totals
  double totalSaleAmt = sales.fold(0, (sum, item) => sum + (item.amount ?? 0));
  
  // TODO: Get Expense Total
  // double totalExpense = ...
  
  return {
    'totalSale': totalSaleAmt,
    'totalExpense': 0.0, // Placeholder
    'netCash': totalSaleAmt - 0.0,
  };
});

class DaySettlementScreen extends ConsumerWidget {
  const DaySettlementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(settlementDataProvider);
    final shiftAsync = ref.watch(currentShiftProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Day Settlement & Closure")),
      body: dataAsync.when(
        data: (data) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const Icon(Icons.check_circle_outline, size: 80, color: Colors.green),
                const SizedBox(height: 20),
                const Text("Shift Summary", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),
                
                _row("Total Sales:", "₹ ${data['totalSale'].toStringAsFixed(2)}"),
                _row("Total Expenses:", "₹ ${data['totalExpense'].toStringAsFixed(2)}"),
                const Divider(),
                _row("Net Cash in Hand:", "₹ ${data['netCash'].toStringAsFixed(2)}", isBold: true),
                
                const Spacer(),
                
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () async {
                      final shift = shiftAsync.value;
                      if (shift != null) {
                         await ref.read(dayBusinessControllerProvider.notifier).closeShift(
                           shift.id!, 
                           1, // Admin ID 
                           data['totalSale'], 
                           data['totalExpense'],
                         );
                         if (context.mounted) {
                           Navigator.pop(context); // Back to Home
                           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Shift Closed Successfully!")));
                         }
                      }
                    },
                    child: const Text("CONFIRM CLOSE SHIFT", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text("Error: $e")),
      ),
    );
  }

  Widget _row(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 18, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
