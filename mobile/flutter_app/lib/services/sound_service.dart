import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Plays bundled WAV sound effects from `assets/sfx/` while respecting the SFX toggle.
class SoundService {
  static bool enabled = true;
  static final Map<String, AudioPlayer> _players = {};

  static Future<void> _playSfx(String name, {VoidCallback? haptic}) async {
    if (!enabled) return;
    try {
      haptic?.call();
      final player = _players.putIfAbsent(name, AudioPlayer.new);
      await player.stop();
      await player.play(AssetSource('sfx/$name.wav'));
    } catch (_) {
      // Never let audio errors block navigation or tests
    }
  }

  static Future<void> tap() =>
      _playSfx('tap', haptic: HapticFeedback.lightImpact);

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
}
