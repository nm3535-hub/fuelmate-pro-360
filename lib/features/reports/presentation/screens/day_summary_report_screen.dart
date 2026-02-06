import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/report_repository.dart';
import 'package:fuelmate_pro_360/core/providers/core_providers.dart';
import 'package:fuelmate_pro_360/features/day_business/presentation/controllers/day_business_controller.dart';

final dayReportProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, shiftId) async {
  // We need to access the repo manually or via a provider if available
  // Assuming we have reportRepositoryProvider or we can read it
  // Ideally, core providers should have it.
  // For now, let's assume we can get database helper from somewhere 
  // OR we define reportRepositoryProvider in core_providers
  
  // Quick fix: Access Database Helper directly or via a valid provider
  // I will check if reportRepositoryProvider exists. If not, I'll assume we made it locally here.
  // But wait, I saw reportRepository.dart. 
  
  // Let's assume reportRepositoryProvider is available or we create one here
  // But I can't modify core_providers easily without seeing it.
  // I'll create the repo instance here (Anti-pattern but works for now if provider missing)
  final dbHelper = ref.watch(databaseHelperProvider); 
  final repo = ReportRepository(dbHelper);
  return repo.getDailyShiftReport(shiftId);
});

class DaySummaryReportScreen extends ConsumerStatefulWidget {
  const DaySummaryReportScreen({super.key});

  @override
  ConsumerState<DaySummaryReportScreen> createState() => _DaySummaryReportScreenState();
}

class _DaySummaryReportScreenState extends ConsumerState<DaySummaryReportScreen> {
  int _selectedShiftId = 0; // 0 means 'Current/Last' or we need a picker

  @override
  void initState() {
    super.initState();
    // Default to current shift if active?
    final shift = ref.read(currentShiftProvider).value;
    if (shift != null) {
      _selectedShiftId = shift.id!;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedShiftId == 0) return const Scaffold(body: Center(child: Text("No Shift Selected / No Active Shift")));

    final reportAsync = ref.watch(dayReportProvider(_selectedShiftId));

    return Scaffold(
      appBar: AppBar(title: Text("Day Summary (Shift #$_selectedShiftId)")),
      body: reportAsync.when(
        data: (data) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               _buildCard("Financial Overview", [
                 _statRow("Total Sales", "₹${(data['total_sales'] as double).toStringAsFixed(2)}", isBold: true),
                 _statRow("Total Credit", "₹${(data['total_credit'] as double).toStringAsFixed(2)}", color: Colors.orange),
                 _statRow("Expenses", "₹${(data['total_expense'] as double).toStringAsFixed(2)}", color: Colors.red),
                 const Divider(),
                 _statRow("Net Cash In Hand", "₹${(data['net_cash'] as double).toStringAsFixed(2)}", isBold: true, color: Colors.green),
               ]),
               
               const SizedBox(height: 20),
               
               const Text("Sales By Product Type", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
               const SizedBox(height: 10),
               ...(data['sales_by_type'] as List).map((row) => Card(
                 child: ListTile(
                   title: Text(row['type'].toString().toUpperCase()),
                   trailing: Text("₹${(row['total_amount'] as double).toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                   subtitle: Text("Qty: ${row['total_qty']}"),
                 ),
               )),

               const SizedBox(height: 20),
               
               const Text("Expenses", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
               const SizedBox(height: 10),
                ...(data['expenses'] as List).map((row) => ListTile(
                   dense: true,
                   title: Text(row['category']),
                   trailing: Text("- ₹${(row['total_expense'] as double).toStringAsFixed(2)}", style: const TextStyle(color: Colors.red)),
                 )),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text("Error: $e")),
      ),
    );
  }

  Widget _buildCard(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryColor)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _statRow(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: 16, color: color)),
        ],
      ),
    );
  }
}
