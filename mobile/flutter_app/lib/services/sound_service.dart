import 'package:flutter/services.dart';

class SoundService {
  static bool enabled = true;

  static Future<void> tap() async {
    if (!enabled) return;
    try {
      await SystemSound.play(SystemSoundType.click);
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static Future<void> success() async {
    if (!enabled) return;
    try {
      await SystemSound.play(SystemSoundType.click);
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }
}
