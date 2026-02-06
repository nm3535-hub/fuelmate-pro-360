import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../controllers/purchase_controller.dart';
import 'purchase_entry_screen.dart';

class PurchaseDashboardScreen extends ConsumerWidget {
  const PurchaseDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(purchaseListProvider);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: listAsync.when(
        data: (purchases) {
          return Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                     const Text("Purchase History", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                     ElevatedButton.icon(
                       icon: const Icon(Icons.add),
                       label: const Text("New Purchase"),
                       style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                       onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PurchaseEntryScreen())),
                     ),
                  ],
                ),
              ),
              
              // List
              Expanded(
                child: purchases.isEmpty 
                  ? const Center(child: Text("No Purchases found.")) 
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: purchases.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = purchases[index];
                        return Card(
                          elevation: 2,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.teal.shade50,
                              child: Icon(
                                item.type == 'Fuel' ? Icons.local_gas_station : Icons.shopping_bag,
                                color: Colors.teal,
                              ),
                            ),
                            title: Text("${item.type} - ₹${item.amount.toStringAsFixed(2)}"),
                            subtitle: Text("${DateFormat('dd-MMM-yyyy').format(item.date)} • Inv: ${item.invoiceNo ?? '-'}"),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text("${item.quantity} units", style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text("Rate: ${item.rate}"),
                              ],
                            ),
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
