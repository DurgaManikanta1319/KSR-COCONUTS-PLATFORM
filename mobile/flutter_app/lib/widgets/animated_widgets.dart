import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'ksr_buddy.dart';

/// Smooth staggered entrance animation (fade + upward slide).
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 520),
    this.offsetY = 22,
  });

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _opacity = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    if (widget.delay == Duration.zero) {
      _ctrl.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _ctrl.forward();
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: _slide.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Tactile spring scale-down on press for cards and buttons.
class BouncyTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;

  const BouncyTap({
    super.key,
    required this.child,
    this.onTap,
    this.scaleDown = 0.96,
  });

  @override
  State<BouncyTap> createState() => _BouncyTapState();
}

class _BouncyTapState extends State<BouncyTap> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _pressed ? widget.scaleDown : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// Subtle animated shimmer placeholder for loading states.
class ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;

  const ShimmerBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final base = cs.surfaceContainerHighest.withValues(alpha: 0.45);
    final highlight = cs.surface.withValues(alpha: 0.85);

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = _ctrl.value * 2 - 1;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            gradient: LinearGradient(
              begin: Alignment(-1 + t, -0.3),
              end: Alignment(1 + t, 0.3),
              colors: [base, highlight, base],
            ),
          ),
        );
      },
    );
  }
}

/// Smoothly rolls rupee amounts up/down using TweenAnimationBuilder.
class AnimatedRupeeText extends StatelessWidget {
  final double amount;
  final TextStyle? style;
  final String prefix;

  const AnimatedRupeeText({
    super.key,
    required this.amount,
    this.style,
    this.prefix = '₹',
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: amount),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      builder: (context, val, _) {
        return Text(
          '$prefix${val.toStringAsFixed(0)}',
          style: style,
        );
      },
    );
  }
}

/// Celebratory confetti + animated checkmark dialog on order confirmation.
Future<void> showOrderCelebration(
  BuildContext context, {
  required String title,
  required String subtitle,
}) async {
  await showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Order Confirmed',
    barrierColor: Colors.black.withValues(alpha: 0.6),
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (ctx, _, _) => _OrderCelebrationView(
      title: title,
      subtitle: subtitle,
    ),
  );
}

class _OrderCelebrationView extends StatefulWidget {
  final String title;
  final String subtitle;

  const _OrderCelebrationView({required this.title, required this.subtitle});

  @override
  State<_OrderCelebrationView> createState() => _OrderCelebrationViewState();
}

class _OrderCelebrationViewState extends State<_OrderCelebrationView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, _) => CustomPaint(
                painter: _ConfettiPainter(progress: _ctrl.value),
              ),
            ),
          ),
        ),
        Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 28),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: cs.outline),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.3, end: 1.0),
                        duration: const Duration(milliseconds: 520),
                        curve: Curves.elasticOut,
                        builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: cs.tertiary.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const KsrBuddySvg(KsrBuddyIcon.success, size: 48),
                        ),
                      ),
                      const SizedBox(width: 12),
                      KsrFloatBob(
                        distance: 6,
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/coconut_buddy.png',
                            width: 68,
                            height: 68,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(widget.title, style: tt.headlineMedium, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(widget.subtitle, style: tt.bodyMedium, textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Done'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  _ConfettiPainter({required this.progress});

  static final _colors = [
    const Color(0xFF2D8A56),
    const Color(0xFFC86D3B),
    const Color(0xFFE5A952),
    const Color(0xFFA7F45D),
    const Color(0xFFE11D48),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(42);
    final opacity = (1.0 - progress).clamp(0.0, 1.0);
    for (int i = 0; i < 45; i++) {
      final startX = rng.nextDouble() * size.width;
      final drift = (rng.nextDouble() - 0.5) * 90;
      final speed = 0.5 + rng.nextDouble() * 0.9;
      final y = (progress * speed * size.height * 0.95) - 20;
      final x = startX + math.sin(progress * 6 + i) * 18 + drift * progress;
      final paint = Paint()
        ..color = _colors[i % _colors.length].withValues(alpha: opacity);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * 8 + i);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-5, -3, 10, 6),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

enum ParticleType { leaves, drops, confetti, snow, sparkles }

/// Wrap any screen or popup body to render smooth moving particles on top.
class Particles extends StatefulWidget {
  const Particles({
    super.key,
    required this.child,
    this.type = ParticleType.leaves,
    this.count = 18,
  });

  final Widget child;
  final ParticleType type;
  final int count;

  @override
  State<Particles> createState() => _ParticlesState();
}

class _ParticlesState extends State<Particles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 14))
        ..repeat();

  late final List<_ParticleItem> _items = () {
    final r = math.Random(7);
    return List.generate(
      widget.count,
      (_) => _ParticleItem(
        x: r.nextDouble(),
        y: r.nextDouble(),
        size: 5 + r.nextDouble() * 8,
        speed: 1 + r.nextInt(3),
        phase: r.nextDouble() * 2 * math.pi,
        color: r.nextInt(4),
      ),
    );
  }();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;

    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _ParticlesPainter(_c, _items, widget.type),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ParticleItem {
  const _ParticleItem({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.phase,
    required this.color,
  });

  final double x, y, size, phase;
  final int speed, color;
}

class _ParticlesPainter extends CustomPainter {
  _ParticlesPainter(this.t, this.items, this.type) : super(repaint: t);

  final Animation<double> t;
  final List<_ParticleItem> items;
  final ParticleType type;

  static const _colors = [
    Color(0xFF15522E),
    Color(0xFF4E9A2A),
    Color(0xFFF2B632),
    Color(0xFF8B5A2B),
  ];

  @override
  void paint(Canvas canvas, Size s) {
    for (final p in items) {
      final move = (p.y + t.value * p.speed) % 1.0;
      final sway = math.sin(t.value * 2 * math.pi * p.speed + p.phase) * 18;
      final y = type == ParticleType.drops ? 1 - move : move;

      canvas.save();
      canvas.translate(p.x * s.width + sway, y * (s.height + 40) - 20);

      switch (type) {
        case ParticleType.leaves:
          // Cute falling mini Coconut Buddy
          canvas.rotate(math.sin(t.value * 2 * math.pi * p.speed + p.phase) * 0.25);
          final r = (p.size * 1.15).clamp(6.5, 11.5);
          // Coconut body
          canvas.drawCircle(
            Offset.zero,
            r,
            Paint()..color = const Color(0xFF66BB6A).withValues(alpha: 0.42),
          );
          // Cream top crown
          canvas.drawArc(
            Rect.fromCircle(center: Offset.zero, radius: r),
            -math.pi * 0.85,
            math.pi * 0.7,
            true,
            Paint()..color = const Color(0xFFFFF8E1).withValues(alpha: 0.55),
          );
          // Tiny stem & leaf
          canvas.drawLine(
            Offset(0, -r),
            Offset(r * 0.15, -r * 1.35),
            Paint()
              ..color = const Color(0xFF6D4C41).withValues(alpha: 0.5)
              ..strokeWidth = 1.4
              ..strokeCap = StrokeCap.round,
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset(r * 0.45, -r * 1.25), width: r * 0.7, height: r * 0.34),
            Paint()..color = const Color(0xFF43A047).withValues(alpha: 0.5),
          );
          // Cute eyes
          final eyePaint = Paint()..color = const Color(0xFF0B3B13).withValues(alpha: 0.65);
          canvas.drawCircle(Offset(-r * 0.3, r * 0.05), r * 0.13, eyePaint);
          canvas.drawCircle(Offset(r * 0.3, r * 0.05), r * 0.13, eyePaint);
        case ParticleType.drops:
          canvas.drawCircle(
            Offset.zero,
            p.size * .6,
            Paint()..color = const Color(0xFF7FC4E8).withValues(alpha: .36),
          );
        case ParticleType.confetti:
          canvas.rotate(t.value * 4 * math.pi * p.speed + p.phase);
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size * .7,
              height: p.size * 1.3,
            ),
            Paint()..color = _colors[p.color].withValues(alpha: .72),
          );
        case ParticleType.snow:
          final r = (p.size * .42).clamp(2.2, 5.5);
          canvas.drawCircle(
            Offset.zero,
            r,
            Paint()..color = Colors.white.withValues(alpha: .65),
          );
        case ParticleType.sparkles:
          final pulse = 0.5 + 0.5 * math.sin(t.value * 6 * math.pi + p.phase);
          canvas.rotate(t.value * 2 * math.pi + p.phase);
          final starPaint = Paint()
            ..color = const Color(0xFFFFD54F).withValues(alpha: 0.35 + pulse * 0.5)
            ..strokeWidth = 1.4
            ..strokeCap = StrokeCap.round;
          final len = p.size * 0.7;
          canvas.drawLine(Offset(-len, 0), Offset(len, 0), starPaint);
          canvas.drawLine(Offset(0, -len), Offset(0, len), starPaint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ParticlesPainter old) => old.type != type;
}

/// Tactile button press scale-down animation.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child});

  final Widget child;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _down = true),
      onPointerUp: (_) => setState(() => _down = false),
      onPointerCancel: (_) => setState(() => _down = false),
      child: AnimatedScale(
        scale: _down ? .95 : 1,
        duration: const Duration(milliseconds: 100),
        child: widget.child,
      ),
    );
  }
}

/// Animated rotating neon-border card with hover & press glow boost.
class NeonBorderCard extends StatefulWidget {
  final Widget child;
  final double borderRadius;
  final double borderWidth;
  final bool active;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;

  const NeonBorderCard({
    super.key,
    required this.child,
    this.borderRadius = 22,
    this.borderWidth = 1.6,
    this.active = false,
    this.onTap,
    this.backgroundColor,
    this.padding,
  });

  @override
  State<NeonBorderCard> createState() => _NeonBorderCardState();
}

class _NeonBorderCardState extends State<NeonBorderCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  bool _hovered = false;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _ctrl.repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final neonHighlight = isDark ? const Color(0xFFDFFF00) : const Color(0xFFE8FF70);
    final cs = Theme.of(context).colorScheme;
    final boosted = widget.active || _hovered || _pressed;
    final bg = widget.backgroundColor ?? cs.surface;

    final cardContent = RepaintBoundary(
      child: AnimatedScale(
        scale: _pressed ? 0.97 : (_hovered ? 1.01 : 1.0),
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          final angle = reducedMotion ? 0.4 : _ctrl.value * math.pi * 2;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: EdgeInsets.all(boosted ? widget.borderWidth + 0.4 : 1.1),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              gradient: SweepGradient(
                transform: GradientRotation(angle),
                colors: boosted
                    ? [
                        neonHighlight,
                        const Color(0xFF35C978),
                        const Color(0xFF073B25),
                        const Color(0xFF35C978),
                        neonHighlight,
                      ]
                    : [
                        const Color(0xFF35C978).withValues(alpha: 0.75),
                        neonHighlight.withValues(alpha: 0.75),
                        const Color(0xFF073B25).withValues(alpha: 0.45),
                        const Color(0xFF35C978).withValues(alpha: 0.85),
                        const Color(0xFF35C978).withValues(alpha: 0.75),
                      ],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF35C978).withValues(
                    alpha: boosted ? 0.45 : 0.25,
                  ),
                  blurRadius: boosted ? 20 : 8,
                  spreadRadius: boosted ? 1 : 0,
                ),
                BoxShadow(
                  color: neonHighlight.withValues(
                    alpha: boosted ? 0.24 : 0.10,
                  ),
                  blurRadius: boosted ? 14 : 6,
                ),
              ],
            ),
            child: Container(
              padding: widget.padding,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(
                  (widget.borderRadius - 1.5).clamp(4.0, 40.0),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: child,
            ),
          );
        },
        child: widget.child,
        ),
      ),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: widget.onTap == null
          ? cardContent
          : GestureDetector(
              onTapDown: (_) => setState(() => _pressed = true),
              onTapUp: (_) => setState(() => _pressed = false),
              onTapCancel: () => setState(() => _pressed = false),
              onTap: widget.onTap,
              child: cardContent,
            ),
    );
  }
}

/// Tactile neon-glowing action button with subtle shimmer and press animation.
class NeonActionButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final bool loading;

  const NeonActionButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.loading = false,
  });

  @override
  State<NeonActionButton> createState() => _NeonActionButtonState();
}

class _NeonActionButtonState extends State<NeonActionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _shimmer.repeat();
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final neonHighlight = isDark ? const Color(0xFFDFFF00) : const Color(0xFFE8FF70);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final disabled = widget.onPressed == null || widget.loading;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: PressScale(
        child: AnimatedBuilder(
          animation: _shimmer,
          builder: (context, _) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: disabled
                      ? [
                          const Color(0xFF35C978).withValues(alpha: 0.45),
                          const Color(0xFF073B25).withValues(alpha: 0.45),
                        ]
                      : const [
                          Color(0xFF073B25),
                          Color(0xFF1D7E4A),
                          Color(0xFF35C978),
                        ],
                ),
                border: Border.all(
                  color: neonHighlight.withValues(
                    alpha: _hovered ? 0.95 : 0.72,
                  ),
                  width: 1.3,
                ),
                boxShadow: disabled
                    ? const []
                    : [
                        BoxShadow(
                          color: const Color(0xFF35C978).withValues(
                            alpha: _hovered ? 0.50 : 0.35,
                          ),
                          blurRadius: _hovered ? 20 : 12,
                          offset: const Offset(0, 4),
                        ),
                        BoxShadow(
                          color: neonHighlight.withValues(
                            alpha: _hovered ? 0.35 : 0.16,
                          ),
                          blurRadius: 8,
                        ),
                      ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (!reducedMotion && !disabled)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: FractionallySizedBox(
                            alignment: Alignment(-1.8 + (_shimmer.value * 3.6), 0),
                            widthFactor: 0.35,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withValues(alpha: 0.0),
                                    Colors.white.withValues(alpha: 0.16),
                                    Colors.white.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: disabled ? null : widget.onPressed,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (widget.loading)
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFFA7F45D),
                                  ),
                                )
                              else
                                Icon(
                                  widget.icon,
                                  color: const Color(0xFFA7F45D),
                                  size: 19,
                                ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  widget.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Live animated deep-coconut-green background with cyber-net mesh,
/// floating palm leaves, and twinkling sparkles.
class CyberLeafSparkleBackground extends StatefulWidget {
  final Widget child;

  const CyberLeafSparkleBackground({super.key, required this.child});

  @override
  State<CyberLeafSparkleBackground> createState() =>
      _CyberLeafSparkleBackgroundState();
}

class _CyberLeafSparkleBackgroundState
    extends State<CyberLeafSparkleBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF0C2B1D),
                Color(0xFF103524),
                Color(0xFF0B2418),
              ],
            ),
          ),
        ),
        if (!reducedMotion)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _CyberLeafSparklePainter(_ctrl),
                ),
              ),
            ),
          ),
        widget.child,
      ],
    );
  }
}

class _CyberLeafSparklePainter extends CustomPainter {
  _CyberLeafSparklePainter(this.anim) : super(repaint: anim);

  final Animation<double> anim;

  static const _lime = Color(0xFFA6F060);
  static const _gold = Color(0xFFE0B45A);

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    final rng = math.Random(11);

    // 1. Cyber-net mesh (drifting connected nodes)
    final nodes = <Offset>[];
    for (var i = 0; i < 14; i++) {
      final bx = rng.nextDouble();
      final by = rng.nextDouble();
      final phase = rng.nextDouble() * math.pi * 2;
      final nx = (bx + math.sin(t * math.pi * 2 + phase) * 0.05) * size.width;
      final ny = (by + math.cos(t * math.pi * 2 + phase) * 0.04) * size.height;
      nodes.add(Offset(nx, ny));
    }

    final linePaint = Paint()..strokeWidth = 0.8;
    final maxDist = size.width * 0.34;
    for (var i = 0; i < nodes.length; i++) {
      for (var j = i + 1; j < nodes.length; j++) {
        final d = (nodes[i] - nodes[j]).distance;
        if (d < maxDist) {
          final alpha = (1.0 - (d / maxDist)) * 0.14;
          linePaint.color = _lime.withValues(alpha: alpha);
          canvas.drawLine(nodes[i], nodes[j], linePaint);
        }
      }
      canvas.drawCircle(
        nodes[i],
        2.0,
        Paint()..color = _lime.withValues(alpha: 0.22),
      );
    }

    // 2. Floating leaves
    for (var i = 0; i < 14; i++) {
      final x = rng.nextDouble() * size.width;
      final start = rng.nextDouble();
      final leafSize = 7.0 + rng.nextDouble() * 8.0;
      final y = ((start + t) % 1.0) * (size.height + 60) - 30;
      final sway = math.sin(t * 2 * math.pi * 2 + i);

      canvas.save();
      canvas.translate(x + sway * 22, y);
      canvas.rotate(sway + i);
      final path = Path()
        ..moveTo(-leafSize, 0)
        ..quadraticBezierTo(0, -leafSize * 0.55, leafSize, 0)
        ..quadraticBezierTo(0, leafSize * 0.55, -leafSize, 0);
      canvas.drawPath(path, Paint()..color = _lime.withValues(alpha: 0.18));
      canvas.restore();
    }

    // 3. Twinkling sparkles
    for (var i = 0; i < 14; i++) {
      final sx = rng.nextDouble() * size.width;
      final sy = rng.nextDouble() * size.height;
      final pulse = 0.5 + 0.5 * math.sin(t * math.pi * 6 + i * 1.3);
      final r = 2.5 + pulse * 3.5;
      final color = (i.isEven ? _gold : _lime).withValues(alpha: 0.18 + pulse * 0.35);
      final p = Paint()
        ..color = color
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(sx - r, sy), Offset(sx + r, sy), p);
      canvas.drawLine(Offset(sx, sy - r), Offset(sx, sy + r), p);
    }
  }

  @override
  bool shouldRepaint(_CyberLeafSparklePainter oldDelegate) => false;
}

/// Subtle diagonal light sweep for logos, primary CTAs, and hero cards.
class KsrShimmerSweep extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final BorderRadius borderRadius;
  final Color sweepColor;

  const KsrShimmerSweep({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 2400),
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.sweepColor = const Color(0x44FFFFFF),
  });

  @override
  State<KsrShimmerSweep> createState() => _KsrShimmerSweepState();
}

class _KsrShimmerSweepState extends State<KsrShimmerSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Stack(
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (_, _) {
                  final pos = -1.2 + _ctrl.value * 3.4;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(pos - 0.5, -0.8),
                        end: Alignment(pos + 0.5, 0.8),
                        colors: [
                          Colors.transparent,
                          widget.sweepColor,
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gentle continuous vertical float (for Coconut Buddy, empty bag icon, etc.).
class KsrFloatBob extends StatefulWidget {
  final Widget child;
  final double distance;
  final Duration duration;

  const KsrFloatBob({
    super.key,
    required this.child,
    this.distance = 6.0,
    this.duration = const Duration(milliseconds: 2200),
  });

  @override
  State<KsrFloatBob> createState() => _KsrFloatBobState();
}

class _KsrFloatBobState extends State<KsrFloatBob>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final dy = math.sin(_ctrl.value * math.pi) * -widget.distance;
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
      child: widget.child,
    );
  }
}

/// Soft pulsing glow & scale for badges, emergency icons, and CTA buttons.
class KsrPulseGlow extends StatefulWidget {
  final Widget child;
  final Color glowColor;
  final double minScale;
  final double maxScale;

  const KsrPulseGlow({
    super.key,
    required this.child,
    this.glowColor = const Color(0xFFA7F45D),
    this.minScale = 1.0,
    this.maxScale = 1.04,
  });

  @override
  State<KsrPulseGlow> createState() => _KsrPulseGlowState();
}

class _KsrPulseGlowState extends State<KsrPulseGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final t = Curves.easeInOut.transform(_ctrl.value);
        final scale = widget.minScale + (widget.maxScale - widget.minScale) * t;
        return Transform.scale(scale: scale, child: child);
      },
      child: widget.child,
    );
  }
}

/// Rotating neon ring + vertical scanning light beam for Biometric Auth.
class KsrScanningRing extends StatefulWidget {
  final double size;
  final bool scanning;
  final Widget child;

  const KsrScanningRing({
    super.key,
    this.size = 70,
    this.scanning = true,
    required this.child,
  });

  @override
  State<KsrScanningRing> createState() => _KsrScanningRingState();
}

class _KsrScanningRingState extends State<KsrScanningRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context) || !widget.scanning) {
      return SizedBox(width: widget.size, height: widget.size, child: Center(child: widget.child));
    }
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, child) {
          final scanY = -1.0 + (_ctrl.value * 2.0);
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.rotate(
                angle: _ctrl.value * 2 * math.pi,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        Color(0x00A6F060),
                        Color(0xFFA6F060),
                        Color(0xFFFDE047),
                        Color(0x00A6F060),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                width: widget.size - 5,
                height: widget.size - 5,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF0A3718),
                ),
              ),
              ClipOval(
                child: SizedBox(
                  width: widget.size - 8,
                  height: widget.size - 8,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      child!,
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment(0, scanY),
                          child: Container(
                            height: 3,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  const Color(0xFFA6F060).withValues(alpha: 0.9),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// Gentle horizontal shake when an error string becomes non-null.
class KsrShakeOnError extends StatefulWidget {
  final Widget child;
  final String? errorKey;

  const KsrShakeOnError({super.key, required this.child, required this.errorKey});

  @override
  State<KsrShakeOnError> createState() => _KsrShakeOnErrorState();
}

class _KsrShakeOnErrorState extends State<KsrShakeOnError>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    if (widget.errorKey != null) _ctrl.forward();
  }

  @override
  void didUpdateWidget(covariant KsrShakeOnError oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorKey != null && widget.errorKey != oldWidget.errorKey) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final dx = math.sin(_ctrl.value * math.pi * 4) * (1 - _ctrl.value) * 8;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: widget.child,
    );
  }
}
