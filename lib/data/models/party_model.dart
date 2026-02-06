class PartyModel {
  final int? id;
  final String name;
  final String type; // 'Customer', 'Vendor', 'Both'
  final String? mobile;
  final double limitAmount;
  final double currentBalance; // +ve = Receivable, -ve = Payable
  final bool isActive;

  PartyModel({
    this.id,
    required this.name,
    required this.type,
    this.mobile,
    this.limitAmount = 0.0,
    this.currentBalance = 0.0,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'mobile': mobile,
      'limit_amount': limitAmount,
      'current_balance': currentBalance,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory PartyModel.fromMap(Map<String, dynamic> map) {
    return PartyModel(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      mobile: map['mobile'],
      limitAmount: map['limit_amount'] ?? 0.0,
      currentBalance: map['current_balance'] ?? 0.0,
      isActive: map['is_active'] == 1,
    );
  }
}
