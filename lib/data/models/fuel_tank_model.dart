class FuelTankModel {
  final int? id;
  final String name; // e.g., "Tank-1"
  final int productId; // References ProductModel
  final double capacity;
  final double currentStock;

  FuelTankModel({
    this.id,
    required this.name,
    required this.productId,
    required this.capacity,
    required this.currentStock,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'product_id': productId,
      'capacity': capacity,
      'current_stock': currentStock,
    };
  }

  @override
  String toString() {
    return 'FuelTankModel{id: $id, name: $name, productId: $productId, currentStock: $currentStock}';
  }

  factory FuelTankModel.fromMap(Map<String, dynamic> map) {
    return FuelTankModel(
      id: map['id'],
      name: map['name'],
      productId: map['product_id'],
      capacity: map['capacity'],
      currentStock: map['current_stock'],
    );
  }
}
