import 'notification_service.dart';

/// Delivers OTP verification codes via an instant local notification (Play Store
/// policy compliant — no restricted `SEND_SMS` permission required).
class SmsService {
  SmsService._();

  static Future<bool> sendDirectSms({
    required String rawPhone,
    required String message,
  }) async {
    final phone = rawPhone.replaceAll(RegExp(r'[^0-9+]'), '').trim();
    final body = message.trim();
    if (phone.isEmpty || body.isEmpty) return false;

    try {
      await NotificationService.showInstantNotification(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title: 'KSR Coconuts™ OTP ($phone)',
        body: body,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
