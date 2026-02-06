import 'package:flutter/material.dart';

class CustomDipScreen extends StatelessWidget {
  const CustomDipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom Dip Calculator')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calculate, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Quick Calculator', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Use this for manual calculations without saving to tank history.', style: TextStyle(color: Colors.grey)),
            SizedBox(height: 20),
            // TODO: Reuse Calculator Widget from Controller logic integration
             Text('Coming Soon: Standalone ASTM Calculator'),
          ],
        ),
      ),
    );
  }
}