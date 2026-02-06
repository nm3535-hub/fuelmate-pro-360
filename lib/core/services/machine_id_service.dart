import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

final machineIdServiceProvider = Provider((ref) => MachineIdService());

// Also provide the async value for UI usage
final machineIdProvider = FutureProvider<String>((ref) async {
  return await ref.read(machineIdServiceProvider).getMachineId();
});

class MachineIdService {
  Future<String> getMachineId() async {
    if (!Platform.isWindows) {
      return "UNKNOWN_PLATFORM";
    }

    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    final WindowsDeviceInfo windowsInfo = await deviceInfo.windowsInfo;

    // We combine multiple hardware identifiers to create a robust fingerprint
    // Note: device_info_plus on Windows provides deviceId, but we can make it more unique
    // by hashing a combination of constant fields.
    
    final rawId = "${windowsInfo.deviceId}-${windowsInfo.userName}-${windowsInfo.computerName}";
    
    // Hash it to make it look like a standard key and hide raw info
    final bytes = utf8.encode(rawId);
    final digest = sha256.convert(bytes);
    
    // Take first 16 chars of hex string for a cleaner ID
    return digest.toString().substring(0, 16).toUpperCase();
  }
}
