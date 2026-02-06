import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pointycastle/export.dart';
import 'package:pointycastle/asn1.dart';

import '../app_state/app_state_enum.dart';
import 'machine_id_service.dart';

final licenseServiceProvider = Provider<LicenseService>((ref) {
  return LicenseService(ref);
});

class LicenseService {
  final Ref ref;
  LicenseService(this.ref);

  /// 🔐 PUBLIC KEY (PASTE public_key.pem HERE)
  static const String _publicKeyPem = '''
-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAvJbo57wF0iby61wBn+1O
FxjGPtqvt2LkRcIPADn5xE4nZ//L/pouz8n3DS3FUHIrOlAdENJ3I5LZqBoTku2J
9KHSQd4ayfWB1+M8LlYkkUpSo0gdKV85QJg8oNHMST8b69KjHzKBkrhlESnKcSqq
eeStvekzLnYwiagl42o2XLyFCBtgX4cALkZjLfaV18SFxFQd8vlZ9juOudxZ0Sjp
88JYQbzw2yipkLRy0hxCue/BycIpEss1JSnz7Kdo99jTBTlm3e81dZezysAYqnlq
zuBydhmplNZWdaeXwYfvsMP5E/AnrHBWJPG3q/9nfZRIeUrTr5OvDz67m7Kt/9mh
ZQIDAQAB
-----END PUBLIC KEY-----
''';

  // ===================================================
  // MAIN LICENSE VERIFY
  // ===================================================
  AppState verifyLicense(File licenseFile) {
    try {
      final raw = licenseFile.readAsStringSync();
      final Map<String, dynamic> data = jsonDecode(raw);

      // 1️⃣ Extract signature
      final signatureBase64 = data.remove('signature') as String;
      final signatureBytes = base64Decode(signatureBase64);

      // 2️⃣ Canonical JSON
      final canonicalJson = jsonEncode(data);
      final messageBytes = utf8.encode(canonicalJson);

      // 3️⃣ Verify signature
      final valid = _verifySignature(
        message: messageBytes,
        signature: signatureBytes,
      );

      if (!valid) return AppState.licenseInvalid;

      // 4️⃣ Machine ID check
      final machineId = ref.read(machineIdProvider);
      if (data['machine_id'] != machineId) {
        return AppState.licenseInvalid;
      }

      // 5️⃣ Date check
      final now = DateTime.now();
      final from = DateTime.parse(data['valid_from']);
      final to = DateTime.parse(data['valid_to']);

      if (now.isBefore(from) || now.isAfter(to)) {
        return AppState.licenseInvalid;
      }

      return AppState.licensedActive;
    } catch (_) {
      return AppState.licenseInvalid;
    }
  }

  // ===================================================
  // RSA SIGNATURE VERIFY
  // ===================================================
  bool _verifySignature({
    required List<int> message,
    required List<int> signature,
  }) {
    final publicKey = _rsaPublicKeyFromPem(_publicKeyPem);

    final signer = RSASigner(
      SHA256Digest(),
      '0609608648016503040201', // SHA256 OID
    );

    signer.init(false, PublicKeyParameter<RSAPublicKey>(publicKey));

    return signer.verifySignature(
      Uint8List.fromList(message),
      RSASignature(Uint8List.fromList(signature)),
    );
  }

  // ===================================================
  // PEM → RSA PUBLIC KEY (STABLE VERSION)
  // ===================================================
  RSAPublicKey _rsaPublicKeyFromPem(String pem) {
    final cleanPem = pem
        .replaceAll('-----BEGIN PUBLIC KEY-----', '')
        .replaceAll('-----END PUBLIC KEY-----', '')
        .replaceAll('\n', '')
        .trim();

    final bytes = base64.decode(cleanPem);

    final asn1Parser = ASN1Parser(bytes);
    final topLevelSeq = asn1Parser.nextObject() as ASN1Sequence;

    // SubjectPublicKeyInfo → BIT STRING
    final publicKeyBitString = topLevelSeq.elements![1] as ASN1BitString;

    final publicKeyBytes = Uint8List.fromList(publicKeyBitString.stringValues!);

    final publicKeyAsn =
        ASN1Parser(publicKeyBytes).nextObject() as ASN1Sequence;

    // Fixed: Removed .toBigInteger() as it's no longer needed in PointyCastle
    final modulus = (publicKeyAsn.elements![0] as ASN1Integer).integer!;

    final exponent = (publicKeyAsn.elements![1] as ASN1Integer).integer!;

    return RSAPublicKey(modulus, exponent);
  }
}
