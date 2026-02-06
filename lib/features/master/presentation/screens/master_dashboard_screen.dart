import 'package:flutter/material.dart';
import 'asset_master_screen.dart';
import 'employee_master_screen.dart';
import 'party_master_screen.dart';
import 'product_master_screen.dart';
import 'mpd_master_screen.dart';

class MasterDashboardScreen extends StatelessWidget {
  const MasterDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Master Data Management")),
      body: GridView.count(
        crossAxisCount: 3,
        padding: const EdgeInsets.all(24),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.3,
        children: [
           _buildCard(
            context,
            "Dispenser (MPD)",
            Icons.charging_station,
            Colors.orange,
            const MpdMasterScreen(),
          ),
          _buildCard(
            context,
            "Products",
            Icons.inventory_2,
            Colors.brown,
            const ProductMasterScreen(),
          ),
          _buildCard(
            context,
            "Assets (Tanks/Nozzles)",
            Icons.local_gas_station,
            Colors.blue,
            const AssetMasterScreen(),
          ),
          _buildCard(
            context,
            "Employees",
            Icons.people,
            Colors.green,
            const EmployeeMasterScreen(),
          ),
          _buildCard(
            context,
            "Parties (Credit/Vendors)",
            Icons.account_balance_wallet,
            Colors.purple,
            const PartyMasterScreen(),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, String title, IconData icon, Color color, Widget screen) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: color.withValues(alpha: 0.1),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
