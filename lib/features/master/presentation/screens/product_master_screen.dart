import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/product_model.dart';
import '../controllers/product_controller.dart';

class ProductMasterScreen extends ConsumerWidget {
  const ProductMasterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Product Master"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddEditDialog(context, null),
          ),
        ],
      ),
      body: productsAsync.when(
        data: (products) {
          if (products.isEmpty) {
            return const Center(child: Text("No products found. Add one!"));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                elevation: 2,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getColor(product.type),
                    child: Icon(_getIcon(product.type), color: Colors.white),
                  ),
                  title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${product.type} • ₹${product.currentPrice.toStringAsFixed(2)} / ${product.unit}"),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _showAddEditDialog(context, product),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Color _getColor(String type) {
    switch (type) {
      case 'Fuel': return Colors.orange;
      case 'Lube': return Colors.blue;
      case 'Goods': return Colors.green;
      default: return Colors.grey;
    }
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'Fuel': return Icons.local_gas_station;
      case 'Lube': return Icons.water_drop;
      case 'Goods': return Icons.shopping_bag;
      default: return Icons.category;
    }
  }

  void _showAddEditDialog(BuildContext context, ProductModel? product) {
    showDialog(
      context: context,
      builder: (_) => ProductDialog(product: product),
    );
  }
}

class ProductDialog extends ConsumerStatefulWidget {
  final ProductModel? product;
  const ProductDialog({super.key, this.product});

  @override
  ConsumerState<ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends ConsumerState<ProductDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _priceCtrl;
  String _selectedType = 'Fuel';
  String _unit = 'Ltr';

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.product?.name ?? '');
    _priceCtrl = TextEditingController(text: widget.product?.currentPrice.toString() ?? '');
    _selectedType = widget.product?.type ?? 'Fuel';
    _unit = widget.product?.unit ?? 'Ltr';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product == null ? "Add Product" : "Edit Product"),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: "Product Name"),
              validator: (v) => v!.isEmpty ? "Required" : null,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _selectedType,
              decoration: const InputDecoration(labelText: "Type"),
              items: ['Fuel', 'Lube', 'Goods', 'Service']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedType = v!),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    decoration: const InputDecoration(labelText: "Current Price (₹)"),
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty ? "Required" : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    initialValue: _unit,
                    decoration: const InputDecoration(labelText: "Unit"),
                    onChanged: (v) => _unit = v,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final name = _nameCtrl.text;
              final price = double.tryParse(_priceCtrl.text) ?? 0.0;
              
              if (widget.product == null) {
                // Add
                await ref.read(productControllerProvider.notifier).addProduct(
                  name: name,
                  type: _selectedType,
                  price: price,
                  unit: _unit,
                );
              } else {
                // Edit
                final updated = ProductModel(
                  id: widget.product!.id,
                  name: name,
                  type: _selectedType,
                  currentPrice: price,
                  unit: _unit,
                  isActive: widget.product!.isActive,
                );
                await ref.read(productControllerProvider.notifier).updateProduct(updated);
              }

              if (context.mounted) Navigator.pop(context);
            }
          },
          child: const Text("Save"),
        ),
      ],
    );
  }
}
