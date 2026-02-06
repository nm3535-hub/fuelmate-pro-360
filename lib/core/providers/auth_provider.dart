import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_model.dart';
import '../database/database_helper.dart';

// 1. State definition (User is nullable: null = logged out)
class AuthState extends StateNotifier<UserModel?> {
  AuthState() : super(null);

  // Login Logic
  Future<bool> login(String username, String password) async {
    // Basic validation
    if (username.isEmpty || password.isEmpty) return false;

    // Check DB
      final userMap = await DatabaseHelper().loginUser(username, password);
      if (userMap != null) {
        state = UserModel.fromMap(userMap);
        return true;
      }
      return false;
  }

  // Logout
  void logout() {
    state = null;
  }
}

// 2. Provider definition
final authProvider = StateNotifierProvider<AuthState, UserModel?>((ref) {
  return AuthState();
});
