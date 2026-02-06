import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/user_model.dart';
import '../controllers/auth_controller.dart';

class UserManagementScreen extends ConsumerStatefulWidget {
  const UserManagementScreen({super.key});

  @override
  ConsumerState<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends ConsumerState<UserManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController(); // For new/reset
  String _selectedRole = 'Operator';
  final bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(usersListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("User Management")),
      body: usersAsync.when(
        data: (users) => _buildUserList(users),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Error: $err")),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddUserDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildUserList(List<UserModel> users) {
    return ListView.builder(
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        final isMe = ref.read(currentUserProvider)?.id == user.id;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: user.isActive ? Colors.green : Colors.grey,
              child: Text(user.username[0].toUpperCase()),
            ),
            title: Text(user.username, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("Role: ${user.role} | Status: ${user.isActive ? 'Active' : 'Inactive'}"),
            trailing: isMe 
              ? const Chip(label: Text("You")) 
              : PopupMenuButton<String>(
                  onSelected: (value) => _handleUserAction(value, user),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit_role', child: Text("Change Role")),
                    PopupMenuItem(
                      value: 'toggle_status', 
                      child: Text(user.isActive ? "Deactivate" : "Activate"),
                    ),
                    const PopupMenuItem(value: 'reset_pass', child: Text("Reset Password")),
                  ],
                ),
          ),
        );
      },
    );
  }

  Future<void> _handleUserAction(String action, UserModel user) async {
    if (action == 'toggle_status') {
      final updatedUser = UserModel(
        id: user.id,
        username: user.username,
        passwordHash: user.passwordHash,
        role: user.role,
        isActive: !user.isActive,
      );
      await ref.read(authControllerProvider.notifier).updateUser(updatedUser);
      ref.refresh(usersListProvider);
    } else if (action == 'reset_pass') {
      _showResetPasswordDialog(user);
    } else if (action == 'edit_role') {
      _showChangeRoleDialog(user);
    }
  }

  void _showAddUserDialog() {
    _usernameController.clear();
    _passwordController.clear();
    _selectedRole = 'Operator';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Create New User"),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               TextFormField(
                 controller: _usernameController,
                 decoration: const InputDecoration(labelText: "Username"),
                 validator: (v) => v!.isEmpty ? "Required" : null,
               ),
               TextFormField(
                 controller: _passwordController,
                 decoration: const InputDecoration(labelText: "Password"),
                 obscureText: true,
                 validator: (v) => v!.isEmpty ? "Required" : null,
               ),
               DropdownButtonFormField<String>(
                 initialValue: _selectedRole,
                 items: ['Admin', 'Manager', 'Accountant', 'Operator']
                     .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                     .toList(),
                 onChanged: (val) => _selectedRole = val!,
                 decoration: const InputDecoration(labelText: "Role"),
               ),
               const SizedBox(height: 10),
               const Text("Note: 'Accountant' has access to Accounting only.", style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                final newUser = UserModel(
                  username: _usernameController.text,
                  passwordHash: "", // Will be hashed by controller
                  role: _selectedRole,
                );
                await ref.read(authControllerProvider.notifier).createUser(newUser, _passwordController.text);
                if(context.mounted) Navigator.pop(context);
                ref.refresh(usersListProvider);
              }
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }
  
  void _showResetPasswordDialog(UserModel user) {
      _passwordController.clear();
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
           title: Text("Reset Password for ${user.username}"),
           content: TextField(
             controller: _passwordController,
             decoration: const InputDecoration(labelText: "New Password"),
             obscureText: true,
           ),
           actions: [
             TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
             ElevatedButton(
               onPressed: () async {
                 if (_passwordController.text.isNotEmpty) {
                    await ref.read(authControllerProvider.notifier).changePassword(user.id!, _passwordController.text);
                    if(context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password Reset Successfully")));
                    }
                 }
               },
               child: const Text("Reset"),
             )
           ]
        ),
      );
  }
  
  void _showChangeRoleDialog(UserModel user) {
     String tempRole = user.role;
     showDialog(
        context: context,
        builder: (context) => AlertDialog(
           title: Text("Change Role for ${user.username}"),
           content: StatefulBuilder(
             builder: (context, setState) => DropdownButton<String>(
                 value: tempRole,
                 items: ['Admin', 'Manager', 'Accountant', 'Operator']
                     .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                     .toList(),
                 onChanged: (val) => setState(() => tempRole = val!),
                 isExpanded: true,
             ),
           ),
           actions: [
             TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
             ElevatedButton(
               onPressed: () async {
                 final updatedUser = UserModel(
                    id: user.id,
                    username: user.username,
                    passwordHash: user.passwordHash,
                    role: tempRole,
                    isActive: user.isActive,
                 );
                 await ref.read(authControllerProvider.notifier).updateUser(updatedUser);
                 if(context.mounted) Navigator.pop(context);
                 ref.refresh(usersListProvider);
               },
               child: const Text("Update Role"),
             )
           ]
        ),
      );
  }
}

// Simple provider for fetching users
final usersListProvider = FutureProvider<List<UserModel>>((ref) async {
  final repo = ref.watch(authRepositoryProvider);
  return await repo.getAllUsers();
});
