import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Places phone calls directly via the device SIM (`TelecomManager` / `ACTION_CALL`)
/// with automatic `url_launcher` `tel:` fallback — no Twilio required.
class DialerService {
  DialerService._();

  static const MethodChannel _channel = MethodChannel('com.ksrcoconuts.app/dialer');

  static Future<bool> callDirect(String rawPhone) async {
    final phone = rawPhone.replaceAll(RegExp(r'[^0-9+]'), '').trim();
    if (phone.isEmpty) return false;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final ok = await _channel.invokeMethod<bool>('callDirect', {'phone': phone});
        if (ok == true) return true;
      } catch (_) {
        // Fall through to url_launcher tel: fallback
      }
    }

    try {
      final uri = Uri(scheme: 'tel', path: phone);
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri);
      }
    } catch (_) {
      // Ignore on headless tests or unsupported platforms
    }
    return false;
  }
}
