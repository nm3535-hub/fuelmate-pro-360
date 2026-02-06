import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../data/models/user_model.dart';
import '../../data/auth_repository.dart';

// Repository Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(DatabaseHelper());
});

// User State Provider
final currentUserProvider = StateProvider<UserModel?>((ref) => null);

// Auth Controller Implementation
class AuthController extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthRepository _repository;
  final Ref _ref;

  AuthController(this._repository, this._ref) : super(const AsyncValue.data(null));

  Future<bool> login(String username, String password) async {
    state = const AsyncValue.loading();
    try {
      // Hash Password
      final bytes = utf8.encode(password);
      final passwordHash = sha256.convert(bytes).toString();

      final user = await _repository.login(username, passwordHash);
      
      // If we reach here, user is valid (repository throws on failure now)
      if (user != null) {
        _ref.read(currentUserProvider.notifier).state = user;
        state = AsyncValue.data(user);
        return true;
      }
      return false;
      
    } catch (e, st) {
      state = AsyncValue.error(e.toString().replaceAll("Exception:", "").trim(), st);
      return false;
    }
  }

  void logout() {
    _ref.read(currentUserProvider.notifier).state = null;
    state = const AsyncValue.data(null);
  }

  // Admin Features
  Future<void> createUser(UserModel user, String password) async {
    final bytes = utf8.encode(password);
    final passwordHash = sha256.convert(bytes).toString();
    
    // Create new user with hashed password
    final newUser = UserModel(
      username: user.username,
      passwordHash: passwordHash,
      role: user.role,
      isActive: user.isActive,
    );
    
    await _repository.registerUser(newUser);
  }
  
  Future<void> updateUser(UserModel user) async {
      await _repository.updateUser(user);
  }
  
  Future<void> changePassword(int userId, String newPassword) async {
      final bytes = utf8.encode(newPassword);
      final passwordHash = sha256.convert(bytes).toString();
      await _repository.updatePassword(userId, passwordHash);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AsyncValue<UserModel?>>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return AuthController(repo, ref);
});
