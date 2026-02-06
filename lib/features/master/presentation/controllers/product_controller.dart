import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../data/models/product_model.dart';

// --- States ---
// We might need separate states for different entities or one big state.
// For simplicity and separation, let's use separate providers for each entity list.

// 1. Products List Provider
final productsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final repository = ref.watch(masterRepositoryProvider);
  return repository.getProducts();
});

// 2. Product Controller (for Add/Edit/Delete)
class ProductController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  ProductController(this.ref) : super(const AsyncValue.data(null));

  Future<void> addProduct({
    required String name,
    required String type,
    required double price,
    String unit = 'Ltr',
  }) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(masterRepositoryProvider);
      final product = ProductModel(
        name: name,
        type: type,
        currentPrice: price,
        unit: unit,
      );
      await repository.addProduct(product);
      ref.invalidate(productsProvider); // Refresh the list
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateProduct(ProductModel product) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(masterRepositoryProvider);
      await repository.updateProduct(product);
      ref.invalidate(productsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final productControllerProvider = StateNotifierProvider<ProductController, AsyncValue<void>>((ref) {
  return ProductController(ref);
});
