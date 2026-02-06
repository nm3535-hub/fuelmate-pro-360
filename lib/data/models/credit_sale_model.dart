class CreditSaleModel {
  final int? id;
  final int shiftId;
  final int partyId;
  final double amount;
  final String? vehicleNo;
  final String? slipNo;
  final String? itemDetails; // JSON or String
  final int employeeId;
  final bool isInvoiced;
  final int? invoiceId;

  CreditSaleModel({
    this.id,
    required this.shiftId,
    required this.partyId,
    required this.amount,
    this.vehicleNo,
    this.slipNo,
    this.itemDetails,
    required this.employeeId,
    this.isInvoiced = false,
    this.invoiceId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'shift_id': shiftId,
      'party_id': partyId,
      'amount': amount,
      'vehicle_no': vehicleNo,
      'slip_no': slipNo,
      'item_details': itemDetails,
      'employee_id': employeeId,
      'is_invoiced': isInvoiced ? 1 : 0,
      'invoice_id': invoiceId,
    };
  }

  factory CreditSaleModel.fromMap(Map<String, dynamic> map) {
    return CreditSaleModel(
      id: map['id'],
      shiftId: map['shift_id'],
      partyId: map['party_id'],
      amount: map['amount'],
      vehicleNo: map['vehicle_no'],
      slipNo: map['slip_no'],
      itemDetails: map['item_details'],
      employeeId: map['employee_id'],
      isInvoiced: map['is_invoiced'] == 1,
      invoiceId: map['invoice_id'],
    );
  }
}
