import 'package:flutter/material.dart';

class CreditPartyMasterScreen extends StatelessWidget {
  const CreditPartyMasterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Credit Party Master')),
      body: const Center(
        child: Text(
          'Credit Party Master\n(Coming Soon)',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
