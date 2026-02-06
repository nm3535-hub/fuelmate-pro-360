class PurchaseModel {
  final int? id;
  final DateTime date;
  final int? vendorId; // Link to Party
  final int? productId; // Link to Product (for Fuel/Lube)
  final String type; // 'Fuel', 'Lube', 'Asset'
  final double quantity;
  final double rate;
  final double amount;
  final String? invoiceNo;
  final String? description;
  final bool isAsset;

  PurchaseModel({
    this.id,
    required this.date,
    this.vendorId,
    this.productId,
    required this.type,
    this.quantity = 0,
    this.rate = 0,
    required this.amount,
    this.invoiceNo,
    this.description,
    this.isAsset = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'vendor_id': vendorId,
      'product_id': productId,
      'type': type,
      'quantity': quantity,
      'rate': rate,
      'amount': amount,
      'invoice_no': invoiceNo,
      'description': description,
      'is_asset': isAsset ? 1 : 0,
    };
  }

  factory PurchaseModel.fromMap(Map<String, dynamic> map) {
    return PurchaseModel(
      id: map['id'],
      date: DateTime.parse(map['date']),
      vendorId: map['vendor_id'],
      productId: map['product_id'],
      type: map['type'],
      quantity: map['quantity'] ?? 0,
      rate: map['rate'] ?? 0,
      amount: map['amount'],
      invoiceNo: map['invoice_no'],
      description: map['description'],
      isAsset: map['is_asset'] == 1,
    );
  }
}
