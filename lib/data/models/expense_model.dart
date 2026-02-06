class ExpenseModel {
  final int? id;
  final int shiftId;
  final String category;
  final double amount;
  final String? description;
  final int employeeId;

  ExpenseModel({
    this.id,
    required this.shiftId,
    required this.category,
    required this.amount,
    this.description,
    required this.employeeId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'shift_id': shiftId,
      'category': category,
      'amount': amount,
      'description': description,
      'employee_id': employeeId,
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'],
      shiftId: map['shift_id'],
      category: map['category'],
      amount: map['amount'],
      description: map['description'],
      employeeId: map['employee_id'],
    );
  }
}
