import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../master/presentation/screens/party_master_screen.dart';
import 'ro_settings_screen.dart';

class SettingsMasterScreen extends ConsumerWidget {
  const SettingsMasterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings & Master Setup"),
        backgroundColor: const Color(0xFF1F3C88),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader("General Settings"),
          _buildSettingTile(
            context,
            title: "RO Profile",
            subtitle: "Manage Pump details, Address, and Tax Info",
            icon: Icons.store,
            color: Colors.blue,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ROSettingsScreen())),
          ),
          
          const SizedBox(height: 20),
          _buildSectionHeader("Master Data Setup"),
          _buildSettingTile(
            context,
            title: "Credit Party Master",
            subtitle: "Manage Customers, Vendors, and Credit Limits",
            icon: Icons.people_alt,
            color: Colors.purple,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PartyMasterScreen())),
          ),
          
          // Add more master screens here in future (Tanks, Nozzles, etc if moved)
          _buildSettingTile(
            context, 
            title: "Tanks & Nozzles (Coming Soon)", 
            subtitle: "Configure hardware setup", 
            icon: Icons.propane_tank, 
            color: Colors.grey,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey[700],
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildSettingTile(BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
