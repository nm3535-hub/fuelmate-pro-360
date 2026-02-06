import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/app_state/app_state_provider.dart';
import '../../../../core/services/machine_id_service.dart';

class ActivationScreen extends ConsumerStatefulWidget {
  const ActivationScreen({super.key});

  @override
  ConsumerState<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends ConsumerState<ActivationScreen> {
  String _machineId = "Loading...";
  String _statusMessage = "";
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMachineId();
  }

  Future<void> _loadMachineId() async {
    final id = await ref.read(machineIdServiceProvider).getMachineId();
    setState(() {
      _machineId = id;
    });
  }

  Future<void> _requestActivation() async {
    // Open WhatsApp
    final text =
        "Fuelmate Pro 360 Activation Request\nMachine ID: $_machineId\nStatus: Requesting License";
    final url = Uri.parse("https://wa.me/?text=${Uri.encodeComponent(text)}");

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      setState(
        () => _statusMessage = "Could not launch WhatsApp. Copy ID manually.",
      );
    }
  }

  Future<void> _uploadLicense() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['lic'], // 👈 CHANGE HERE
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _isLoading = true;
          _statusMessage = "Verifying license...";
        });

        final file = File(result.files.single.path!);
        final content = (await file.readAsString()).trim(); // 👈 IMPORTANT

        final status = await ref
            .read(appStateProvider.notifier)
            .activateLicense(content);

        setState(() {
          _isLoading = false;
          _statusMessage = status == LicenseStatus.valid
              ? "Activation Successful!"
              : "Activation Failed: ${status.name}";
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = "Error reading license file";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          width: 500,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_person, size: 64, color: Color(0xFF1F3C88)),
              const SizedBox(height: 24),
              const Text(
                "Product Activation",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                "This copy of FuelMate Pro 360 is not activated or trial has expired.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),

              // Machine ID Display
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Machine ID: ",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SelectableText(
                      _machineId,
                      style: const TextStyle(fontFamily: 'Courier'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Actions
              if (_isLoading)
                const CircularProgressIndicator()
              else
                Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _requestActivation,
                      icon: const Icon(Icons.send),
                      label: const Text("Request Activation via WhatsApp"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _uploadLicense,
                      icon: const Icon(Icons.upload_file),
                      label: const Text("Upload License File (license.json)"),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  ],
                ),

              if (_statusMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Text(
                    _statusMessage,
                    style: TextStyle(
                      color: _statusMessage.contains("Success")
                          ? Colors.green
                          : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
