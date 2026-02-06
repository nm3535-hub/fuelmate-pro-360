import '../../../../core/database/database_helper.dart';
import '../../../../data/models/user_model.dart';

class AuthRepository {
  final DatabaseHelper _dbHelper;

  AuthRepository(this._dbHelper);

  Future<UserModel?> login(String username, String password) async {
    // 1. Find User by Username
    final List<Map<String, dynamic>> userMaps = await _dbHelper.query(
      'users',
      where: 'username = ?',
      args: [username],
    );

    if (userMaps.isEmpty) {
      // DEBUG: User does not exist
      throw Exception("User '$username' not found in database.");
    }
    
    final userMap = userMaps.first;
    
    // 2. Check Password
    if (userMap['password_hash'] != password) { // 'password' arg here is already hashed from controller
       // DEBUG: Password mismatch
       throw Exception("Incorrect password for '$username'.");
    }
    
    // 3. Check Active
    if (userMap['is_active'] != 1) {
        throw Exception("Account is disabled.");
    }

    return UserModel.fromMap(userMap);
  }

  Future<int> registerUser(UserModel user) async {
    return await _dbHelper.insert('users', user.toMap());
  }
  
  Future<List<UserModel>> getAllUsers() async {
    final List<Map<String, dynamic>> maps = await _dbHelper.query('users');
    return List.generate(maps.length, (i) => UserModel.fromMap(maps[i]));
  }
  
  Future<int> updateUser(UserModel user) async {
    return await _dbHelper.update(
      'users',
      user.toMap(),
      'id = ?',
      [user.id],
    );
  }
  
  Future<int> updatePassword(int userId, String passwordHash) async {
    return await _dbHelper.update(
      'users',
      {'password_hash': passwordHash},
      'id = ?',
      [userId],
    );
  }
}
