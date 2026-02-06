import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/credit_sale_model.dart';
import '../../../master/presentation/controllers/party_controller.dart';
import '../../data/invoice_repository.dart';

class PendingSalesScreen extends ConsumerStatefulWidget {
  const PendingSalesScreen({super.key});

  @override
  ConsumerState<PendingSalesScreen> createState() => _PendingSalesScreenState();
}

class _PendingSalesScreenState extends ConsumerState<PendingSalesScreen> {
  int? _selectedPartyId;
  List<CreditSaleModel> _pendingSales = [];
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final partiesAsync = ref.watch(partyListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Pending Sales (Uninvoiced)")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. Party Filter
            partiesAsync.when(
              data: (parties) {
                return DropdownButtonFormField<int>(
                  decoration: const InputDecoration(labelText: "Select Credit Party", border: OutlineInputBorder()),
                  value: _selectedPartyId,
                  items: parties.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedPartyId = val;
                    });
                    _fetchPendingSales();
                  },
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (err, st) => Text("Error: $err"),
            ),
            const SizedBox(height: 20),
            
            // 2. Summary
            if (_selectedPartyId != null)
              Container(
                 padding: const EdgeInsets.all(12),
                 color: Colors.blue[50],
                 child: Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                     Text("Pending Bills: ${_pendingSales.length}", style: const TextStyle(fontWeight: FontWeight.bold)),
                     Text("Total: ₹${_calculateTotal()}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.red)),
                   ],
                 ),
              ),

            const SizedBox(height: 10),

            // 3. List
            Expanded(
              child: _isLoading 
                ? const Center(child: CircularProgressIndicator())
                : _pendingSales.isEmpty
                    ? const Center(child: Text("No Pending Sales Found"))
                    : ListView.builder(
                        itemCount: _pendingSales.length,
                        itemBuilder: (context, index) {
                           final sale = _pendingSales[index];
                           return Card(
                             child: ListTile(
                               leading: const Icon(Icons.receipt_long, color: Colors.orange),
                               title: Text("Sale ID: ${sale.id}"), // Replace with Date if available via Join
                               subtitle: Text("Vehicle: ${sale.vehicleNo ?? 'N/A'}"),
                               trailing: Text("₹${sale.amount.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                             ),
                           );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _fetchPendingSales() async {
    if (_selectedPartyId == null) return;
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(invoiceRepositoryProvider);
      final sales = await repo.getUninvoicedSales(partyId: _selectedPartyId!);
      setState(() {
        _pendingSales = sales;
      });
    } catch (e) {
      debugPrint("Error fetching sales: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  double _calculateTotal() {
    return _pendingSales.fold(0, (sum, sale) => sum + sale.amount);
  }
}
