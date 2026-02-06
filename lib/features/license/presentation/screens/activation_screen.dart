import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_state/app_state_manager.dart';
import '../../../../core/services/machine_id_service.dart';
import '../../../../core/services/whatsapp_service.dart';

class ActivationScreen extends ConsumerWidget {
  const ActivationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final machineIdAsync = ref.watch(machineIdProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: Center(
        child: Container(
          width: 460,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 12,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: machineIdAsync.when(
            data: (machineId) => _buildContent(context, ref, machineId),
            loading: () => const CircularProgressIndicator(),
            error: (error, stack) => Text('Error loading Machine ID: $error'),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, String machineId) {
    Future<void> pickAndVerifyLicense() async {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) {
        return;
      }

      final file = File(result.files.single.path!);

      final content = await file.readAsString();

      // Use AppStateManager to activate
      final status = await ref.read(appStateManagerProvider.notifier).activateLicense(content);

      if (!context.mounted) return;

      if (status == LicenseStatus.valid) {
        // Validation logic inside manager updates the state to licensedActive
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('License activated successfully')),
        );
        // Navigation handled by main.dart listener
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Activation Failed: ${status.name}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/image/logo_fuelmate_pro_360_dark.png',
          height: 64,
        ),
        const SizedBox(height: 14),
        const Text(
          'Fuelmate Pro 360',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'Smart Fuel Management System',
          style: TextStyle(fontSize: 13, color: Colors.black54),
        ),
        const SizedBox(height: 24),
        const Text(
          'Activation Required',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        const Text(
          'Please activate Fuelmate Pro 360 to continue.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: Colors.black54),
        ),
        const SizedBox(height: 20),

        // MACHINE ID
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F3F7),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Machine ID',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              SelectableText(
                machineId,
                style: const TextStyle(
                  fontSize: 13,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: machineId));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Machine ID copied')),
              );
            },
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('Copy'),
          ),
        ),

        const SizedBox(height: 12),

        // WHATSAPP
        SizedBox(
          width: double.infinity,
          height: 42,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.chat),
            label: const Text('Request Activation via WhatsApp'),
            onPressed: () {
              ref
                  .read(whatsAppServiceProvider)
                  .sendActivationRequest(machineId: machineId);
            },
          ),
        ),

        const SizedBox(height: 12),

        // LICENSE UPLOAD
        SizedBox(
          width: double.infinity,
          height: 42,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.upload_file),
            label: const Text('Upload License File'),
            onPressed: pickAndVerifyLicense,
          ),
        ),

        const SizedBox(height: 16),

        const Text(
          '© Fuelmate Pro 360',
          style: TextStyle(fontSize: 11, color: Colors.black38),
        ),
      ],
    );
  }
}
