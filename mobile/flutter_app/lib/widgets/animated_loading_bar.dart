import 'package:flutter/material.dart';
import '../animations/splash_animations.dart';
import 'animated_harvest_truck.dart';

/// Animated 0%–100% progress indicator with a coconut-loaded delivery truck
/// gliding smoothly along the track.
class AnimatedLoadingBar extends StatelessWidget {
  final SplashAnimations animations;

  const AnimatedLoadingBar({
    super.key,
    required this.animations,
  });

  static const double _truckWidth = 44.0;
  static const double _truckHeight = 24.0;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animations.loadingFade,
      child: AnimatedBuilder(
        animation: animations.loadingProgress,
        builder: (context, _) {
          final progress = animations.loadingProgress.value.clamp(0.0, 1.0);
          final percent = (progress * 100).round();

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final trackWidth = constraints.maxWidth;
                  final maxTravel = (trackWidth - _truckWidth).clamp(0.0, trackWidth);
                  final truckX = maxTravel * progress;

                  return SizedBox(
                    height: _truckHeight + 12,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Delivery truck riding above the progress bar
                        Positioned(
                          left: truckX,
                          top: 0,
                          child: AnimatedHarvestTruck(
                            wheelAngle: animations.truckWheelAngle,
                            width: _truckWidth,
                            height: _truckHeight,
                          ),
                        ),
                        // Progress track
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.28),
                                width: 0.8,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: progress,
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0xFF2D8A56),
                                          Color(0xFFA7F45D),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Flexible(
                    child: Text(
                      'Harvesting fresh farm catalog...',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                        shadows: [
                          Shadow(color: Colors.black54, blurRadius: 6),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF143D2B).withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFA7F45D).withValues(alpha: 0.55),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      '$percent%',
                      style: const TextStyle(
                        color: Color(0xFFA7F45D),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
