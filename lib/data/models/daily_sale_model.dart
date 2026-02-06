import 'dart:convert';

class DailySaleModel {
  final int? id;
  final DateTime date;
  final String shiftName; // 'Morning', 'Evening', 'Night'
  final int userId; // Manager who entered the data
  final double totalSaleLtrs;
  final double rate;
  final double totalAmount;
  
  // JSON Stored fields
  final Map<String, dynamic> nozzleReadings; // { "Nozzle1": {"opening": 100, "closing": 200}, ... }
  final Map<String, double> paymentSplit; // { "Cash": 5000.0, "Card": 2000.0, "PhonePe": 1000.0 }
  
  // Validation
  final bool isVerified; // Manager verification status

  DailySaleModel({
    this.id,
    required this.date,
    required this.shiftName,
    required this.userId,
    required this.totalSaleLtrs,
    required this.rate,
    required this.totalAmount,
    required this.nozzleReadings,
    required this.paymentSplit,
    this.isVerified = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'shift_name': shiftName,
      'user_id': userId,
      'total_sale_ltrs': totalSaleLtrs,
      'rate': rate,
      'total_amount': totalAmount,
      'nozzle_readings': jsonEncode(nozzleReadings),
      'payment_split': jsonEncode(paymentSplit),
      'is_verified': isVerified ? 1 : 0,
    };
  }

  factory DailySaleModel.fromMap(Map<String, dynamic> map) {
    return DailySaleModel(
      id: map['id'],
      date: DateTime.parse(map['date']),
      shiftName: map['shift_name'],
      userId: map['user_id'],
      totalSaleLtrs: map['total_sale_ltrs'],
      rate: map['rate'],
      totalAmount: map['total_amount'],
      nozzleReadings: jsonDecode(map['nozzle_readings']),
      paymentSplit: Map<String, double>.from(jsonDecode(map['payment_split'])),
      isVerified: map['is_verified'] == 1,
    );
  }

  @override
  String toString() {
    return 'DailySaleModel{id: $id, date: $date, totalAmount: $totalAmount}';
  }
}
