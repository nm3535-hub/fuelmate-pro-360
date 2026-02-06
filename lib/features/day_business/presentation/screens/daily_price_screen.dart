import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../data/models/product_model.dart';
import '../controllers/sales_controller.dart';
import '../../../master/data/master_repository.dart';

class DailyPriceUpdateScreen extends ConsumerStatefulWidget {
  const DailyPriceUpdateScreen({super.key});

  @override
  ConsumerState<DailyPriceUpdateScreen> createState() => _DailyPriceUpdateScreenState();
}

class _PriceRow {
  final ProductModel product;
  final TextEditingController priceCtrl;
  double previousPrice;

  _PriceRow(this.product, double currentPrice)
     : priceCtrl = TextEditingController(text: currentPrice.toStringAsFixed(2)),
       previousPrice = currentPrice;
}

class _DailyPriceUpdateScreenState extends ConsumerState<DailyPriceUpdateScreen> {
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;
  List<_PriceRow> _rows = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  // Load products and existing prices for date
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final products = await ref.read(masterRepositoryProvider).getProducts();
      // Filter only Fuel/CNG
      final fuelProducts = products.where((p) => ['Fuel', 'CNG'].contains(p.type)).toList();
      
      _rows.clear();
      for (var p in fuelProducts) {
        // Try getting price for selected date
        final dailyPrice = await ref.read(salesControllerProvider.notifier).getDailyPrice(p.id!, DateFormat('yyyy-MM-dd').format(_selectedDate));
        // If daily price exists, use it. Else use current master price as default.
        _rows.add(_PriceRow(p, dailyPrice ?? p.currentPrice));
      }
      setState(() => _isLoading = false);
    } catch (e) {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Daily Price Update")),
      body: Column(
        children: [
          // Date Selector
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Row(
              children: [
                const Text("Effective Date:", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(DateFormat('dd-MMM-yyyy').format(_selectedDate)),
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context, 
                      initialDate: _selectedDate, 
                      firstDate: DateTime(2020), 
                      lastDate: DateTime(2030)
                    );
                    if (d != null) {
                      setState(() => _selectedDate = d);
                      _loadData();
                    }
                  },
                ),
              ],
            ),
          ),
          
          Expanded(
            child: _isLoading 
            ? const Center(child: CircularProgressIndicator())
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _rows.length,
                separatorBuilder: (ctx, i) => const Divider(),
                itemBuilder: (ctx, i) {
                  final row = _rows[i];
                  return Row(
                    children: [
                       Expanded(
                         flex: 2,
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text(row.product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                             Text("Current Master Price: ₹${row.product.currentPrice}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                           ],
                         ),
                       ),
                       Expanded(
                         flex: 1,
                         child: TextField(
                           controller: row.priceCtrl,
                           keyboardType: const TextInputType.numberWithOptions(decimal: true),
                           decoration: const InputDecoration(
                             labelText: "Today's Price",
                             border: OutlineInputBorder(),
                             prefixText: "₹"
                           ),
                         ),
                       )
                    ],
                  );
                },
              ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text("SAVE DAILY PRICES"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16)
                ),
                onPressed: _savePrices,
              ),
            ),
          )
        ],
      ),
    );
  }

  Future<void> _savePrices() async {
    try {
      List<Map<String, dynamic>> prices = _rows.map((row) => {
        'product_id': row.product.id,
        'price': double.parse(row.priceCtrl.text),
        'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
        'updated_at': DateTime.now().toIso8601String(),
        'updated_by': 1 // TODO: Auth User
      }).toList();
      
      await ref.read(salesControllerProvider.notifier).saveDailyPrices(prices);
      
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Prices Updated Successfully!"), backgroundColor: Colors.green));
        Navigator.pop(context, true); // Return success
      }
    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));

    }
  }
}
