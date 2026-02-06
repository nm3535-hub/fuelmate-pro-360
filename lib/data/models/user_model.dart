class UserModel {
  final int? id;
  final String username;
  final String passwordHash;
  final String role; // 'Admin', 'Manager', 'Accountant'
  final bool isActive;

  UserModel({
    this.id,
    required this.username,
    required this.passwordHash,
    required this.role,
    this.isActive = true,
  });

  // Convert a User into a Map. The keys must correspond to the names of the
  // columns in the database.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password_hash': passwordHash,
      'role': role,
      'is_active': isActive ? 1 : 0,
    };
  }

  // Implement toString to make it easier to see information about
  // each user when using the print statement.
  @override
  String toString() {
    return 'UserModel{id: $id, username: $username, role: $role, isActive: $isActive}';
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      username: map['username'],
      passwordHash: map['password_hash'],
      role: map['role'],
      isActive: map['is_active'] == 1,
    );
  }
}
