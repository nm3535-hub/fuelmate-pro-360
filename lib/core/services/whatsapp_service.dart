import '../config/app_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

final whatsAppServiceProvider = Provider<WhatsAppService>((ref) {
  return WhatsAppService();
});

class WhatsAppService {
  Future<void> sendActivationRequest({required String machineId}) async {
    final message =
        '''
Fuelmate Pro 360 Activation Request

Machine ID:
$machineId

Customer Name:
Contact Number:
''';

    final encoded = Uri.encodeComponent(message);
    final url = Uri.parse(
      'https://wa.me/${AppConfig.activationWhatsAppNumber}?text=$encoded',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }
}
