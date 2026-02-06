import 'dart:convert';
import 'dart:typed_data';
import 'package:pointycastle/export.dart';
import 'package:pointycastle/asn1.dart';

class ActivationCodeValidator {
  // RSA Public Key (PEM format) - Embedded in app
  // This is a sample key - replace with your actual public key
  static const String publicKeyPem = '''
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

  /// Validates activation code format: BASE64(JSON).SIGNATURE
  static Future<Map<String, dynamic>?> validateAndParse(
    String activationCode,
    String currentAppId,
  ) async {
    try {
      // Split code into payload and signature
      final parts = activationCode.trim().split('.');
      if (parts.length != 2) {
        throw Exception('Invalid activation code format');
      }

      final payloadBase64 = parts[0];
      final signatureBase64 = parts[1];

      // Decode payload
      final payloadJson = utf8.decode(base64Decode(payloadBase64));
      final payload = json.decode(payloadJson) as Map<String, dynamic>;

      // Verify signature
      final isValid = await _verifySignature(payloadBase64, signatureBase64);

      if (!isValid) {
        throw Exception('Invalid signature');
      }

      // Validate App ID
      if (payload['app_id'] != currentAppId) {
        throw Exception('Activation code does not match this device');
      }

      // Validate Product
      if (payload['product'] != 'FM-P-360') {
        throw Exception('Invalid product identifier');
      }

      // Validate Expiry
      final expiresAt = DateTime.parse(payload['expires_at'] as String);
      if (expiresAt.isBefore(DateTime.now())) {
        throw Exception('Activation code has expired');
      }

      return payload;
    } catch (e) {
      return null;
    }
  }

  /// Verify RSA-SHA256 signature
  static Future<bool> _verifySignature(
    String message,
    String signatureBase64,
  ) async {
    try {
      // Parse public key
      final publicKey = _parsePublicKey(publicKeyPem);

      // Decode signature
      final signature = base64Decode(signatureBase64);

      // Create verifier
      final verifier = Signer('SHA-256/RSA');
      verifier.init(false, PublicKeyParameter<RSAPublicKey>(publicKey));

      // Verify
      final messageBytes = utf8.encode(message);
      final rsaSignature = RSASignature(Uint8List.fromList(signature));

      return verifier.verifySignature(
        Uint8List.fromList(messageBytes),
        rsaSignature,
      );
    } catch (e) {
      return false;
    }
  }

  /// Parse PEM formatted public key
  static RSAPublicKey _parsePublicKey(String pem) {
    final rows = pem
        .split('\n')
        .where((row) => !row.startsWith('-----'))
        .join('');
    final keyBytes = base64Decode(rows);

    final asn1Parser = ASN1Parser(Uint8List.fromList(keyBytes));
    final topLevelSeq = asn1Parser.nextObject() as ASN1Sequence;
    final publicKeyBitString = topLevelSeq.elements![1] as ASN1BitString;

    final publicKeyAsn = ASN1Parser(publicKeyBitString.valueBytes);
    final publicKeySeq = publicKeyAsn.nextObject() as ASN1Sequence;
    final modulus = publicKeySeq.elements![0] as ASN1Integer;
    final exponent = publicKeySeq.elements![1] as ASN1Integer;

    return RSAPublicKey(modulus.integer!, exponent.integer!);
  }
}
