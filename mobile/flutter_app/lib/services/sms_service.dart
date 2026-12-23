import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Sends SMS directly via the device's SIM (`SmsManager`) with `sms:` fallback —
/// no Twilio or external SMS gateway required.
class SmsService {
  SmsService._();

  static const MethodChannel _channel = MethodChannel('com.ksrcoconuts.app/sms');

  static Future<bool> sendDirectSms({
    required String rawPhone,
    required String message,
  }) async {
    final phone = rawPhone.replaceAll(RegExp(r'[^0-9+]'), '').trim();
    final body = message.trim();
    if (phone.isEmpty || body.isEmpty) return false;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final ok = await _channel.invokeMethod<bool>('sendSms', {
          'phone': phone,
          'message': body,
        });
        if (ok == true) return true;
      } catch (_) {
        // Fall through to sms: composer fallback
      }
    }

    try {
      final uri = Uri(
        scheme: 'sms',
        path: phone,
        queryParameters: {'body': body},
      );
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri);
      }
    } catch (_) {
      // Ignore on headless tests or unsupported platforms
    }
    return false;
  }
}
