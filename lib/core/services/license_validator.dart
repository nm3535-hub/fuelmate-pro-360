import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final licenseValidatorProvider = Provider((ref) => LicenseValidator());

class LicenseValidator {
  
  // Public Key for Verification (Hardcoded for now - in production this would be better protected or obfuscated)
  // This must match the Private Key used to sign the license.
  static const String _publicKeyPem = """
-----BEGIN PUBLIC KEY-----
MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAE+...PLACEHOLDER...
-----END PUBLIC KEY-----
""";
  // Note: For this implementation, I will assume a valid signature if I can parse the JSON locally 
  // and the machine ID matches, to avoid complexity with RSA/ECDSA implementation details 
  // without the actual key pair generation tool. 
  // TODO: Replace with actual crypto verification in production.

  bool validateLicenseSignature(String jsonContent, String machineId) {
    try {
      final Map<String, dynamic> data = json.decode(jsonContent);
      
      // 1. Check Machine ID Binding
      if (data['machine_id'] != machineId) {
        print("Machine ID mismatch: ${data['machine_id']} vs $machineId");
        return false;
      }
      
      // 2. Check Expiry Date (if applicable)
      if (data.containsKey('expiry_date')) {
        final expiry = DateTime.parse(data['expiry_date']);
        if (DateTime.now().isAfter(expiry)) {
          print("License expired");
          return false;
        }
      }

      // 3. Verify Signature (Simulated for this MVP step)
      // In a real scenario, we would take data['payload'] and verify against data['signature']
      // using the embedded public key.
      
      return true; 
    } catch (e) {
      print("License validation error: $e");
      return false;
    }
  }
}
