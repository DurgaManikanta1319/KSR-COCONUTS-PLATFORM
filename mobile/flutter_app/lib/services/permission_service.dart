import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Requests all required runtime permissions (SMS, Phone, Notifications) on app start.
class PermissionService {
  PermissionService._();

  static const MethodChannel _channel =
      MethodChannel('com.ksrcoconuts.app/permissions');

  static bool _requestedThisLaunch = false;

  static Future<bool> requestAllStartupPermissions() async {
    if (_requestedThisLaunch) return true;
    _requestedThisLaunch = true;

    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }

    try {
      final granted = await _channel.invokeMethod<bool>('requestAllPermissions');
      return granted == true;
    } catch (_) {
      return false;
    }
  }
}
