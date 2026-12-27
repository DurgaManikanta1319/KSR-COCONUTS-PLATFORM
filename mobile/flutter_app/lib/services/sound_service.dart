import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Plays bundled WAV sound effects from `assets/sfx/` while respecting the SFX
/// and Buddy Voice toggles.
class SoundService {
  static bool enabled = true;
  static bool voiceEnabled = true;
  static final Map<String, AudioPlayer> _players = {};

  static Future<void> _playSfx(
    String name, {
    VoidCallback? haptic,
    bool isVoice = false,
  }) async {
    if (isVoice ? !voiceEnabled : !enabled) return;
    try {
      haptic?.call();
      final player = _players.putIfAbsent(name, AudioPlayer.new);
      await player.stop();
      await player.play(AssetSource('sfx/$name.wav'));
    } catch (_) {
      // Never let audio errors block navigation or tests
    }
  }

  static DateTime _lastTapAt = DateTime.fromMillisecondsSinceEpoch(0);

  static Future<void> tap() {
    final now = DateTime.now();
    if (now.difference(_lastTapAt).inMilliseconds < 60) {
      return Future.value();
    }
    _lastTapAt = now;
    return _playSfx('tap', haptic: HapticFeedback.lightImpact);
  }

  static Future<void> digit() =>
      _playSfx('digit', haptic: HapticFeedback.selectionClick);

  static Future<void> otpSent() =>
      _playSfx('send', haptic: HapticFeedback.selectionClick);

  static Future<void> error() =>
      _playSfx('error', haptic: HapticFeedback.heavyImpact);

  static Future<void> success() =>
      _playSfx('success', haptic: HapticFeedback.mediumImpact);

  static Future<void> signOut() =>
      _playSfx('logout', haptic: HapticFeedback.lightImpact);

  // KSR Buddy Audio System cues
  static Future<void> buddyPop() =>
      _playSfx('buddy_pop', haptic: HapticFeedback.lightImpact);

  static Future<void> coconutDrop() =>
      _playSfx('coconut_drop', haptic: HapticFeedback.mediumImpact);

  static Future<void> notification() =>
      _playSfx('notification', haptic: HapticFeedback.lightImpact);

  static Future<void> celebration() =>
      _playSfx('celebration', haptic: HapticFeedback.mediumImpact);

  static Future<void> truckDelivery() =>
      _playSfx('truck_delivery', haptic: HapticFeedback.selectionClick);

  static Future<void> buttonClick() =>
      _playSfx('button_click', haptic: HapticFeedback.selectionClick);

  static Future<void> splashIntro() =>
      _playSfx('buddy_splash');

  static Future<void> securityAlert() =>
      _playSfx('security_alert', haptic: HapticFeedback.mediumImpact);

  static Future<void> buddyVoiceCue() =>
      _playSfx('buddy_pop', haptic: HapticFeedback.lightImpact, isVoice: true);
}
