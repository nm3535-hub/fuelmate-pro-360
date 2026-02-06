import 'package:flutter/material.dart';

class InvoiceRegisterScreen extends StatelessWidget {
  const InvoiceRegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.list_alt, size: 64, color: Colors.blue),
            const SizedBox(height: 16),
            const Text("Invoice Register", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text("List of all generated invoices"),
          ],
        ),
      ),
    );
  }
}
