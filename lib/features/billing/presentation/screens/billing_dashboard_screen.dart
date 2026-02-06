import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/billing_controller.dart';
import 'billing_entry_screen.dart';

class BillingDashboardScreen extends ConsumerWidget {
  const BillingDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(invoiceListProvider);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: listAsync.when(
        data: (invoices) {
          return Column(
            children: [
               // Header
              Container(
                padding: const EdgeInsets.all(20),
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                     const Text("Invoices / Bills", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                     ElevatedButton.icon(
                       icon: const Icon(Icons.add),
                       label: const Text("New Bill"),
                       style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                       onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BillingEntryScreen())),
                     ),
                  ],
                ),
              ),

              Expanded(
                child: invoices.isEmpty
                  ? const Center(child: Text("No Invoices Generated."))
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: invoices.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final inv = invoices[index];
                        return Card(
                          elevation: 2,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.indigo.shade50,
                              child: const Icon(Icons.receipt, color: Colors.indigo),
                            ),
                            title: Text(inv.invoiceNumber),
                            subtitle: Text(inv.type == 'Memo' ? "Cash: ${inv.customerName}" : "Credit Party ID: ${inv.partyId}"),
                            trailing: Text("₹ ${inv.totalAmount}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        );
                      },
                    ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Error: $e")),
      ),
    );
  }
}
