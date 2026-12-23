import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Native Android biometric (fingerprint / face) & device screen lock authentication.
class BiometricService {
  BiometricService._();

  static const MethodChannel _channel =
      MethodChannel('com.ksrcoconuts.app/biometric');

  /// Optional test hook so widget tests can simulate biometric availability & outcome.
  static Future<bool> Function()? testCanAuthenticate;
  static Future<bool> Function({required String title, required String subtitle})?
      testAuthenticate;

  static Future<bool> canAuthenticate() async {
    if (testCanAuthenticate != null) {
      return testCanAuthenticate!();
    }
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      final ok = await _channel.invokeMethod<bool>('canAuthenticate');
      return ok == true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> authenticate({
    String title = 'Unlock KSR Coconuts',
    String subtitle = 'Verify with your fingerprint or screen lock',
  }) async {
    if (testAuthenticate != null) {
      return testAuthenticate!(title: title, subtitle: subtitle);
    }
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      final ok = await _channel.invokeMethod<bool>('authenticate', {
        'title': title,
        'subtitle': subtitle,
      });
      return ok == true;
    } catch (_) {
      return false;
    }
  }
}
