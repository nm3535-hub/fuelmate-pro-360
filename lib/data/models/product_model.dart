class ProductModel {
  final int? id;
  final String name;
  final String type; // 'Fuel', 'Lube', 'Goods', 'Service'
  final String unit; // 'Ltr', 'Pcs'
  final double currentPrice;
  final double currentStock;
  final bool isActive;

  ProductModel({
    this.id,
    required this.name,
    required this.type,
    this.unit = 'Ltr',
    required this.currentPrice,
    this.currentStock = 0.0,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'unit': unit,
      'current_price': currentPrice,
      'current_stock': currentStock,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      unit: map['unit'] ?? 'Ltr',
      currentPrice: map['current_price'],
      currentStock: map['current_stock'] ?? 0.0,
      isActive: map['is_active'] == 1,
    );
  }

  ProductModel copyWith({
    int? id,
    String? name,
    String? type,
    String? unit,
    double? currentPrice,
    double? currentStock,
    bool? isActive,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      unit: unit ?? this.unit,
      currentPrice: currentPrice ?? this.currentPrice,
      currentStock: currentStock ?? this.currentStock,
      isActive: isActive ?? this.isActive,
    );
  }
}
