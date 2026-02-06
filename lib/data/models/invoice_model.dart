class InvoiceModel {
  final int? id;
  final DateTime date;
  final int? partyId;
  final String? customerName;
  final String type; // GST, Non-GST, Memo
  final String generationType; // DIRECT, CONSOLIDATED
  final double totalAmount;
  final String invoiceNumber;
  final double subTotal;
  final double totalTax;
  final double roundOff;
  final String? vehicleNo;
  final String? otherRef;

  // Relation
  final List<InvoiceItemModel> items;

  InvoiceModel({
    this.id,
    required this.date,
    this.partyId,
    this.customerName,
    required this.type,
    this.generationType = 'DIRECT',
    required this.totalAmount,
    required this.invoiceNumber,
    this.subTotal = 0,
    this.totalTax = 0,
    this.roundOff = 0,
    this.vehicleNo,
    this.otherRef,
    this.items = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'party_id': partyId,
      'customer_name': customerName,
      'type': type,
      'generation_type': generationType,
      'total_amount': totalAmount,
      'invoice_number': invoiceNumber,
      'sub_total': subTotal,
      'total_tax': totalTax,
      'round_off': roundOff,
      'vehicle_no': vehicleNo,
      'other_ref': otherRef,
    };
  }

  factory InvoiceModel.fromMap(Map<String, dynamic> map) {
    return InvoiceModel(
      id: map['id'],
      date: DateTime.parse(map['date']),
      partyId: map['party_id'],
      customerName: map['customer_name'],
      type: map['type'],
      generationType: map['generation_type'] ?? 'DIRECT',
      totalAmount: map['total_amount'],
      invoiceNumber: map['invoice_number'],
      subTotal: map['sub_total'] ?? 0.0,
      totalTax: map['total_tax'] ?? 0.0,
      roundOff: map['round_off'] ?? 0.0,
      vehicleNo: map['vehicle_no'],
      otherRef: map['other_ref'],
    );
  }

  InvoiceModel copyWith({
    int? id,
    List<InvoiceItemModel>? items,
  }) {
    return InvoiceModel(
      id: id ?? this.id,
      date: date,
      partyId: partyId,
      customerName: customerName,
      type: type,
      generationType: generationType,
      totalAmount: totalAmount,
      invoiceNumber: invoiceNumber,
      subTotal: subTotal,
      totalTax: totalTax,
      roundOff: roundOff,
      items: items ?? this.items,
      vehicleNo: vehicleNo, 
      otherRef: otherRef
    );
  }
}

class InvoiceItemModel {
  final int? id;
  final int? invoiceId;
  final int? productId;
  final String description;
  final String? hsnCode;
  final double qty;
  final double rate;
  final double taxPercent;
  final String taxType; // GST, VAT, None
  final double taxAmount;
  final double totalAmount;

  InvoiceItemModel({
    this.id,
    this.invoiceId,
    this.productId,
    required this.description,
    this.hsnCode,
    required this.qty,
    required this.rate,
    required this.taxPercent,
    required this.taxType,
    required this.taxAmount,
    required this.totalAmount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'product_id': productId,
      'description': description,
      'hsn_code': hsnCode,
      'qty': qty,
      'rate': rate,
      'tax_percent': taxPercent,
      'tax_type': taxType,
      'tax_amount': taxAmount,
      'total_amount': totalAmount,
    };
  }

  factory InvoiceItemModel.fromMap(Map<String, dynamic> map) {
    return InvoiceItemModel(
      id: map['id'],
      invoiceId: map['invoice_id'],
      productId: map['product_id'],
      description: map['description'],
      hsnCode: map['hsn_code'],
      qty: map['qty'],
      rate: map['rate'],
      taxPercent: map['tax_percent'],
      taxType: map['tax_type'],
      taxAmount: map['tax_amount'],
      totalAmount: map['total_amount'],
    );
  }
}
