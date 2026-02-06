import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../controllers/day_business_controller.dart';
import 'rate_update_screen.dart';
import 'shift_opening_screen.dart';
import 'day_entry_screen.dart';
import 'payment_entry_screen.dart';
import 'counter_sales_screen.dart'; // New
import 'credit_entry_screen.dart';
import 'expenses_screen.dart';
import 'day_settlement_screen.dart';
import '../../../../data/models/daily_shift_model.dart';

class ShiftManagementScreen extends ConsumerWidget {
  const ShiftManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shiftAsync = ref.watch(currentShiftProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Day Business Operations")),
      body: shiftAsync.when(
        data: (shift) {
          if (shift == null || shift.status != 'Open') {
            return _buildShiftClosedUI(context, ref);
          }
          return _buildShiftOpenUI(context, ref, shift);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Error: $err")),
      ),
    );
  }

  Widget _buildShiftClosedUI(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.store_mall_directory, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text("No Shift Active", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const Text("Start a new shift to begin operations"),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.play_arrow),
            label: const Text("START NEW SHIFT"),
            onPressed: () => _startShift(context, ref),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftOpenUI(BuildContext context, WidgetRef ref, DailyShiftModel shift) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildShiftHeader(shift),
          const SizedBox(height: 20),
          
          // Action Grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.1,
            children: [
              _buildActionCard(context, "Fuel Sale", Icons.local_gas_station, Colors.blue, const DayEntryScreen()),
              _buildActionCard(context, "Credit Sale", Icons.credit_score, Colors.purple, const CreditEntryScreen()),
              _buildActionCard(context, "Expenses", Icons.money_off, Colors.red, const ExpensesScreen()),
              _buildActionCard(context, "Lube/Oil Sale", Icons.water_drop, Colors.orange, const CounterSalesScreen()), // New
              _buildActionCard(context, "Payment/Rcpt", Icons.attach_money, Colors.green, const PaymentEntryScreen()),
            ],
          ),
          
          const SizedBox(height: 20),
          const Divider(),
          
          // Settlement
           SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[900], foregroundColor: Colors.white),
              icon: const Icon(Icons.lock),
              label: const Text("DAY SETTLEMENT"),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DaySettlementScreen())),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftHeader(DailyShiftModel shift) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Current Shift", style: TextStyle(color: Colors.blueGrey)),
              Text(DateFormat('dd-MMM-yyyy').format(shift.date), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          Chip(label: Text(shift.status), backgroundColor: Colors.green.shade100),
        ],
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, IconData icon, Color color, Widget screen) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Future<void> _startShift(BuildContext context, WidgetRef ref) async {
    // 1. Confirm Rates First
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const RateUpdateScreen()));
    
    // 2. Open Shift Meter Readings Screen
    // We don't call startShift here directly anymore.
    // The ShiftOpeningScreen will call the controller if confirmed.
    
    if (context.mounted) {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const ShiftOpeningScreen()));
    }
  }
}
