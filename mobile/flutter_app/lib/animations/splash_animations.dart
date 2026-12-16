import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Coordinates all splash screen animations with a single lifecycle manager.
///
/// Uses three dedicated controllers:
/// - [introCtrl]: One-shot staggered entrance for logo, tagline, and loading progress.
/// - [bgCtrl]: Slow cinematic zoom-in/zoom-out and parallax drift.
/// - [ambientCtrl]: Continuous 60fps ambient motion (palm sway, sunlight pulse,
///   coconut float & droplet shine, border glow, and truck wheel rotation).
class SplashAnimations {
  final AnimationController introCtrl;
  final AnimationController bgCtrl;
  final AnimationController ambientCtrl;
  final bool reducedMotion;

  // Staggered intro animations
  late final Animation<double> logoFade;
  late final Animation<double> logoScale;
  late final Animation<double> taglinePrimaryFade;
  late final Animation<Offset> taglinePrimarySlide;
  late final Animation<double> taglineSecondaryFade;
  late final Animation<Offset> taglineSecondarySlide;
  late final Animation<double> contactBadgeFade;
  late final Animation<double> loadingFade;
  late final Animation<double> loadingProgress;

  // Background cinematic motion
  late final Animation<double> bgScale;
  late final Animation<double> bgParallaxX;

  // Ambient continuous animations
  late final Animation<double> glowPulse;
  late final Animation<double> shineSweep;

  SplashAnimations({
    required TickerProvider vsync,
    required this.reducedMotion,
  })  : introCtrl = AnimationController(
          vsync: vsync,
          duration: Duration(milliseconds: reducedMotion ? 450 : 2800),
        ),
        bgCtrl = AnimationController(
          vsync: vsync,
          duration: const Duration(seconds: 9),
        ),
        ambientCtrl = AnimationController(
          vsync: vsync,
          duration: const Duration(seconds: 5),
        ) {
    logoFade = CurvedAnimation(
      parent: introCtrl,
      curve: const Interval(0.0, 0.34, curve: Curves.easeOut),
    );
    logoScale = Tween<double>(
      begin: reducedMotion ? 1.0 : 0.88,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: introCtrl,
        curve: const Interval(0.0, 0.40, curve: Curves.easeOutCubic),
      ),
    );

    taglinePrimaryFade = CurvedAnimation(
      parent: introCtrl,
      curve: const Interval(0.22, 0.50, curve: Curves.easeOut),
    );
    taglinePrimarySlide = Tween<Offset>(
      begin: reducedMotion ? Offset.zero : const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: introCtrl,
        curve: const Interval(0.22, 0.52, curve: Curves.easeOutCubic),
      ),
    );

    taglineSecondaryFade = CurvedAnimation(
      parent: introCtrl,
      curve: const Interval(0.36, 0.64, curve: Curves.easeOut),
    );
    taglineSecondarySlide = Tween<Offset>(
      begin: reducedMotion ? Offset.zero : const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: introCtrl,
        curve: const Interval(0.36, 0.66, curve: Curves.easeOutCubic),
      ),
    );

    contactBadgeFade = CurvedAnimation(
      parent: introCtrl,
      curve: const Interval(0.48, 0.76, curve: Curves.easeOut),
    );

    loadingFade = CurvedAnimation(
      parent: introCtrl,
      curve: const Interval(0.10, 0.32, curve: Curves.easeOut),
    );
    loadingProgress = CurvedAnimation(
      parent: introCtrl,
      curve: const Interval(0.12, 0.96, curve: Curves.easeInOutCubic),
    );

    bgScale = Tween<double>(
      begin: reducedMotion ? 1.0 : 1.0,
      end: reducedMotion ? 1.0 : 1.06,
    ).animate(
      CurvedAnimation(parent: bgCtrl, curve: Curves.easeInOutSine),
    );

    bgParallaxX = Tween<double>(
      begin: reducedMotion ? 0.0 : -8.0,
      end: reducedMotion ? 0.0 : 8.0,
    ).animate(
      CurvedAnimation(parent: bgCtrl, curve: Curves.easeInOutSine),
    );

    glowPulse = Tween<double>(begin: 0.35, end: 0.85).animate(
      CurvedAnimation(parent: ambientCtrl, curve: Curves.easeInOutSine),
    );

    shineSweep = CurvedAnimation(
      parent: ambientCtrl,
      curve: const Interval(0.10, 0.65, curve: Curves.easeInOut),
    );
  }

  /// Gentle vertical float offset (in logical pixels) for the coconut emblem.
  double get coconutFloatY =>
      reducedMotion ? 0.0 : math.sin(ambientCtrl.value * math.pi * 2) * 3.5;

  /// Natural palm frond sway angle in radians.
  double get palmSwayAngle =>
      reducedMotion ? 0.0 : math.sin(ambientCtrl.value * math.pi * 2) * 0.032;

  /// Distant coconut tree horizontal parallax sway in logical pixels.
  double get distantTreeSwayX =>
      reducedMotion ? 0.0 : math.cos(ambientCtrl.value * math.pi * 2) * 4.5;

  /// Continuous wheel rotation angle driven by loading progress.
  double get truckWheelAngle => loadingProgress.value * math.pi * 10;

  void start() {
    introCtrl.forward();
    if (!reducedMotion) {
      bgCtrl.repeat(reverse: true);
      ambientCtrl.repeat();
    }
  }

  void dispose() {
    introCtrl.dispose();
    bgCtrl.dispose();
    ambientCtrl.dispose();
  }
}
