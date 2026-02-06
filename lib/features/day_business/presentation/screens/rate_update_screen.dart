import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/day_business_controller.dart';
import '../../../master/presentation/controllers/product_controller.dart';

class RateUpdateScreen extends ConsumerStatefulWidget {
  const RateUpdateScreen({super.key});

  @override
  ConsumerState<RateUpdateScreen> createState() => _RateUpdateScreenState();
}

class _RateUpdateScreenState extends ConsumerState<RateUpdateScreen> {
  final Map<int, TextEditingController> _controllers = {};
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Daily Rate Update")),
      body: productsAsync.when(
        data: (products) {
          final fuels = products.where((p) => p.type == 'Fuel').toList();

          if (fuels.isEmpty) {
            return const Center(child: Text("No Fuels Configured in Master."));
          }

          return Form(
            key: _formKey,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: fuels.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final product = fuels[index];
                if (!_controllers.containsKey(product.id)) {
                  _controllers[product.id!] = TextEditingController(
                    text: product.currentPrice.toString(),
                  );
                }

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          child: Icon(Icons.local_gas_station, color: _getColor(product.name)),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            product.name,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        SizedBox(
                          width: 150,
                          child: TextFormField(
                            controller: _controllers[product.id],
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Today's Rate (₹)",
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) => v!.isEmpty ? "Required" : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[800],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final Map<int, double> updates = {};
              _controllers.forEach((id, ctrl) {
                updates[id] = double.tryParse(ctrl.text) ?? 0.0;
              });

              await ref.read(dayBusinessControllerProvider.notifier).updateRates(updates);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Rates Updated Successfully!")),
                );
                Navigator.pop(context);
              }
            }
          },
          child: const Text("UPDATE RATES", style: TextStyle(fontSize: 18)),
        ),
      ),
    );
  }
  
  Color _getColor(String name) {
    if (name.toLowerCase().contains("petrol")) return Colors.orange;
    if (name.toLowerCase().contains("diesel")) return Colors.blue;
    return Colors.grey;
  }
}
