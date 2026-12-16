import 'package:flutter/material.dart';
import '../animations/splash_animations.dart';

/// Displays the original KSR Coconuts™ circular emblem with fade-in,
/// scale-up, glowing green border, gentle floating motion, and subtle
/// water-droplet sunlight shine without altering the logo artwork.
class AnimatedKsrLogo extends StatelessWidget {
  final SplashAnimations animations;
  final double size;

  const AnimatedKsrLogo({
    super.key,
    required this.animations,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animations.logoFade,
      child: ScaleTransition(
        scale: animations.logoScale,
        child: AnimatedBuilder(
          animation: animations.ambientCtrl,
          builder: (context, child) {
            final glowAlpha = animations.reducedMotion
                ? 0.45
                : animations.glowPulse.value;

            return Transform.translate(
              offset: Offset(0, animations.coconutFloatY),
              child: Container(
                width: size,
                height: size,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFA7F45D),
                      Color(0xFF2D8A56),
                      Color(0xFF143D2B),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF42B877).withValues(alpha: glowAlpha * 0.55),
                      blurRadius: 26,
                      spreadRadius: 3,
                    ),
                    BoxShadow(
                      color: const Color(0xFF143D2B).withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      child!,
                      if (!animations.reducedMotion)
                        IgnorePointer(
                          child: CustomPaint(
                            painter: _DropletShinePainter(
                              progress: animations.shineSweep.value,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
          child: Container(
            color: Colors.white,
            child: Image.asset(
              'assets/images/logo.jpg',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders a soft, natural sunlight highlight sweep and subtle water-droplet
/// glints over the upper coconut region of the emblem.
class _DropletShinePainter extends CustomPainter {
  final double progress;

  const _DropletShinePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;

    final sweepX = -size.width * 0.35 + (size.width * 1.7 * progress);
    final rect = Rect.fromLTWH(0, 0, size.width, size.height * 0.52);

    final shimmerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.16),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(
        Rect.fromLTWH(sweepX - size.width * 0.18, 0, size.width * 0.36, rect.height),
      );

    canvas.drawRect(rect, shimmerPaint);

    // Subtle specular droplet glints near the center coconut
    final glintOpacity = (1.0 - (progress - 0.5).abs() * 2.0).clamp(0.0, 1.0) * 0.45;
    if (glintOpacity > 0.01) {
      final glintPaint = Paint()
        ..color = Colors.white.withValues(alpha: glintOpacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);

      canvas.drawCircle(
        Offset(size.width * 0.44, size.height * 0.31),
        size.width * 0.016,
        glintPaint,
      );
      canvas.drawCircle(
        Offset(size.width * 0.47, size.height * 0.36),
        size.width * 0.012,
        glintPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_DropletShinePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
