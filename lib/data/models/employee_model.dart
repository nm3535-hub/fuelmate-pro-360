class EmployeeModel {
  final int? id;
  final String name;
  final String? mobile;
  final String role; // 'Attendant', 'Manager'
  final bool isActive;

  EmployeeModel({
    this.id,
    required this.name,
    this.mobile,
    this.role = 'Attendant',
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'mobile': mobile,
      'role': role,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory EmployeeModel.fromMap(Map<String, dynamic> map) {
    return EmployeeModel(
      id: map['id'],
      name: map['name'],
      mobile: map['mobile'],
      role: map['role'] ?? 'Attendant',
      isActive: map['is_active'] == 1,
    );
  }
}
