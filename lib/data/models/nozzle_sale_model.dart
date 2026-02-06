class NozzleSaleModel {
  final int? id;
  final int shiftId;
  final int nozzleId;
  final int productId;
  final int employeeId;
  final double startReading;
  final double endReading;
  final double testQty;
  final double saleQty; // Calculated mostly, but stored for ease
  final double rate;
  final double amount;

  NozzleSaleModel({
    this.id,
    required this.shiftId,
    required this.nozzleId,
    required this.productId,
    required this.employeeId,
    required this.startReading,
    required this.endReading,
    this.testQty = 0.0,
    required this.rate,
    // saleQty and amount are usually calculated, but we allow passing them if read from DB
    double? saleQty,
    double? amount,
  })  : saleQty = saleQty ?? (endReading - startReading - testQty),
        amount = amount ?? ((endReading - startReading - testQty) * rate);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'shift_id': shiftId,
      'nozzle_id': nozzleId,
      'product_id': productId,
      'employee_id': employeeId,
      'start_reading': startReading,
      'end_reading': endReading,
      'test_qty': testQty,
      'rate': rate,
      // 'sale_qty': saleQty, // VIRTUAL columns in DB, don't insert
      // 'amount': amount,    // VIRTUAL columns in DB, don't insert
    };
  }

  factory NozzleSaleModel.fromMap(Map<String, dynamic> map) {
    return NozzleSaleModel(
      id: map['id'],
      shiftId: map['shift_id'],
      nozzleId: map['nozzle_id'],
      productId: map['product_id'],
      employeeId: map['employee_id'],
      startReading: map['start_reading'],
      endReading: map['end_reading'],
      testQty: map['test_qty'] ?? 0.0,
      rate: map['rate'],
      saleQty: map['sale_qty'], // Read from generated column
      amount: map['amount'],    // Read from generated column
    );
  }
}
