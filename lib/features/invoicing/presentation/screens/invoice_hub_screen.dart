import 'package:flutter/material.dart';
import 'consolidated_invoice_screen.dart';

class InvoiceHubScreen extends StatelessWidget {
  const InvoiceHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Invoicing & Billing")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildActionCard(
              context,
              title: "Consolidated Invoice",
              description: "Generate single invoice for multiple credit sales.",
              icon: Icons.receipt,
              color: Colors.blue,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ConsolidatedInvoiceScreen())),
            ),
            const SizedBox(height: 16),
            _buildActionCard(
              context,
              title: "Direct Invoice (Cash/Walk-in)",
              description: "Create instant invoice for Cash/Card customers.",
              icon: Icons.point_of_sale,
              color: Colors.green,
              onTap: () {
                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Direct Invoice Flow - Coming Soon")));
              },
            ),
             const SizedBox(height: 16),
            _buildActionCard(
              context,
              title: "Invoice History",
              description: "View, Print and Manage past invoices.",
              icon: Icons.history,
              color: Colors.purple,
             onTap: () {
                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invoice History - Coming Soon")));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, {required String title, required String description, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Card(
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.1),
                radius: 28,
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(description, style: TextStyle(color: Colors.grey.shade600)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
