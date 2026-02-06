class ShiftModel {
  final int? id;
  final DateTime date;
  final String status;
  final int openedBy;
  final int? closedBy;
  final DateTime? closedAt;
  final double totalSaleAmount;
  final double totalExpenseAmount;
  final double totalCollectionAmount;
  final bool isLocked;

  ShiftModel({
    this.id,
    required this.date,
    required this.status,
    required this.openedBy,
    this.closedBy,
    this.closedAt,
    this.totalSaleAmount = 0.0,
    this.totalExpenseAmount = 0.0,
    this.totalCollectionAmount = 0.0,
    this.isLocked = false,
  });

  factory ShiftModel.fromMap(Map<String, dynamic> map) {
    return ShiftModel(
      id: map['id'],
      date: DateTime.parse(map['date']),
      status: map['status'],
      openedBy: map['opened_by'],
      closedBy: map['closed_by'],
      closedAt: map['closed_at'] != null ? DateTime.parse(map['closed_at']) : null,
      totalSaleAmount: map['total_sale_amount'] ?? 0.0,
      totalExpenseAmount: map['total_expense_amount'] ?? 0.0,
      totalCollectionAmount: map['total_collection_amount'] ?? 0.0,
      isLocked: map['is_locked'] == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'status': status,
      'opened_by': openedBy,
      'closed_by': closedBy,
      'closed_at': closedAt?.toIso8601String(),
      'total_sale_amount': totalSaleAmount,
      'total_expense_amount': totalExpenseAmount,
      'total_collection_amount': totalCollectionAmount,
      'is_locked': isLocked ? 1 : 0,
    };
  }
}
