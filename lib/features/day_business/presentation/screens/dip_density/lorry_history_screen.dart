import 'package:flutter/material.dart';

class LorryHistoryScreen extends StatelessWidget {
  const LorryHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lorry Receipt History')),
       body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_shipping, size: 64, color: Colors.grey),
             SizedBox(height: 16),
            Text('Lorry Receipt Register', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
             SizedBox(height: 8),
            Text('Track fuel receipts and unloadings here.', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
