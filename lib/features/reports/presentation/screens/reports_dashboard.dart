import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'day_summary_report_screen.dart';

class ReportsDashboardScreen extends StatelessWidget {
  const ReportsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Reports & Analytics", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: 1.5,
              children: [
                _buildReportCard(
                  context,
                  "Day Business Summary",
                  Icons.summarize,
                  Colors.blue,
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DaySummaryReportScreen())),
                ),
                _buildReportCard(context, "Stock Register", Icons.inventory, Colors.orange, () {}),
                _buildReportCard(context, "Sales Register", Icons.point_of_sale, Colors.green, () {}),
                _buildReportCard(context, "Employee Sheet", Icons.badge, Colors.purple, () {}),
                _buildReportCard(context, "Credit/Debit Flow", Icons.account_balance, Colors.red, () {}),
                _buildReportCard(context, "Vendor Transactions", Icons.local_shipping, Colors.teal, () {}),
                _buildReportCard(context, "Monthly Report", Icons.calendar_month, Colors.indigo, () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
             BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, size: 30, color: color),
            ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
