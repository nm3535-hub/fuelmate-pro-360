import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/auth_controller.dart';
import 'user_management_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    
    // Safety check: specific UI for lost session
    if (user == null) {
        return Scaffold(
            appBar: AppBar(title: const Text("Session Expired")),
            body: Center(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                        const Text("You are not logged in.", style: TextStyle(fontSize: 18)),
                        const SizedBox(height: 16),
                        ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(), // Go back (likely to login)
                            child: const Text("Go Back"),
                        )
                    ]
                )
            )
        );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        leading: BackButton(onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                           const Text("User Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                           if (user.role == 'Admin')
                               TextButton.icon(
                                   icon: const Icon(Icons.manage_accounts),
                                   label: const Text("Manage Users"),
                                   onPressed: () => Navigator.pushNamed(context, '/user_management')
                                           .catchError((_) => Navigator.push(
                                               context, 
                                               MaterialPageRoute(builder: (_) => const UserManagementScreen())
                                           )),
                               )
                        ]
                    ),
                    const Divider(),
                    const SizedBox(height: 16),
                    _buildReadOnlyField("Username", user.username),
                    const SizedBox(height: 16),
                    _buildReadOnlyField("Role", user.role),
                    const SizedBox(height: 32),
                    
                    const Text("Change Password", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const Divider(),
                    const SizedBox(height: 16),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _passwordController,
                            decoration: const InputDecoration(
                              labelText: "New Password",
                              border: OutlineInputBorder(),
                            ),
                            obscureText: true,
                            validator: (v) => v!.length < 6 ? "Password too short" : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _confirmPasswordController,
                            decoration: const InputDecoration(
                              labelText: "Confirm Password",
                              border: OutlineInputBorder(),
                            ),
                            obscureText: true,
                            validator: (v) => v != _passwordController.text ? "Passwords do not match" : null,
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _changePassword,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                backgroundColor: Colors.blue[800],
                                foregroundColor: Colors.white,
                              ),
                              child: const Text("UPDATE PASSWORD"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Future<void> _changePassword() async {
    if (_formKey.currentState!.validate()) {
      final user = ref.read(currentUserProvider);
      if (user != null && user.id != null) {
        await ref.read(authControllerProvider.notifier).changePassword(user.id!, _passwordController.text);
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password Updated Successfully")));
           _passwordController.clear();
           _confirmPasswordController.clear();
        }
      }
    }
  }
}
