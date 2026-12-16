import 'dart:async';
import 'package:flutter/material.dart';
import '../models/site_models.dart';
import '../services/api_service.dart';
import 'animated_widgets.dart';
import 'shared_widgets.dart';

/// Full-screen cinematic Play Store launch countdown popup controlled from Admin Panel.
Future<void> showLaunchCountdownPopup(
  BuildContext context,
  LaunchCountdown countdown,
) async {
  await showGeneralDialog(
    context: context,
    barrierDismissible: countdown.allowDismiss,
    barrierLabel: 'Play Store Launch Countdown',
    barrierColor: Colors.black.withValues(alpha: 0.92),
    transitionDuration: const Duration(milliseconds: 420),
    pageBuilder: (ctx, anim, secondaryAnim) =>
        _LaunchCountdownDialog(countdown: countdown),
    transitionBuilder: (ctx, anim, secondaryAnim, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _LaunchCountdownDialog extends StatefulWidget {
  final LaunchCountdown countdown;

  const _LaunchCountdownDialog({required this.countdown});

  @override
  State<_LaunchCountdownDialog> createState() => _LaunchCountdownDialogState();
}

class _LaunchCountdownDialogState extends State<_LaunchCountdownDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bgCtrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat(reverse: true);
  Timer? _tick;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = _computeRemaining();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _remaining = _computeRemaining());
    });
  }

  Duration _computeRemaining() {
    final diff = widget.countdown.parsedTarget.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  @override
  void dispose() {
    _tick?.cancel();
    _bgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tt = Theme.of(context).textTheme;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final isLiveNow = _remaining == Duration.zero;

    final days = _remaining.inDays;
    final hours = _remaining.inHours % 24;
    final minutes = _remaining.inMinutes % 60;
    final seconds = _remaining.inSeconds % 60;

    return Scaffold(
      backgroundColor: const Color(0xFF06130E),
      body: Particles(
        type: ParticleType.confetti,
        count: 24,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Cinematic breathing deep-forest backdrop
            AnimatedBuilder(
              animation: _bgCtrl,
              builder: (context, child) {
                final scale = reducedMotion ? 1.0 : 1.0 + (_bgCtrl.value * 0.06);
                return Transform.scale(scale: scale, child: child);
              },
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF06130E),
                      Color(0xFF0F2D20),
                      Color(0xFF174530),
                      Color(0xFF081812),
                    ],
                  ),
                ),
              ),
            ),

            // Soft golden-emerald halo
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.22),
                    radius: 0.85,
                    colors: [
                      const Color(0xFFA7F45D).withValues(alpha: 0.14),
                      const Color(0xFFE5A952).withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
                child: Column(
                  children: [
                    if (widget.countdown.allowDismiss)
                      Align(
                        alignment: Alignment.topRight,
                        child: PressScale(
                          child: IconButton.filledTonal(
                            onPressed: () => Navigator.of(context).pop(),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withValues(alpha: 0.12),
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ),
                      ),
                    const Spacer(),
                    // Emblem
                    FadeSlideIn(
                      child: NeonBorderCard(
                        active: true,
                        borderRadius: 72,
                        padding: const EdgeInsets.all(4),
                        backgroundColor: Colors.white,
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/logo.jpg',
                            width: 112,
                            height: 112,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 60),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5A952).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: const Color(0xFFE5A952).withValues(alpha: 0.6),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.shop_rounded, size: 15, color: Color(0xFFE5A952)),
                            SizedBox(width: 7),
                            Text(
                              'GOOGLE PLAY STORE LAUNCH',
                              style: TextStyle(
                                color: Color(0xFFE5A952),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 110),
                      child: Text(
                        isLiveNow
                            ? '🎉 HAPPY NEW YEAR! WE ARE LIVE!'
                            : widget.countdown.headlineEn,
                        textAlign: TextAlign.center,
                        style: tt.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 150),
                      child: Text(
                        widget.countdown.subtextEn,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFA7F45D),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Live 4-box ticking countdown
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 200),
                      child: Row(
                        children: [
                          _countTile('DAYS', days.toString().padLeft(2, '0')),
                          const SizedBox(width: 10),
                          _countTile('HRS', hours.toString().padLeft(2, '0')),
                          const SizedBox(width: 10),
                          _countTile('MIN', minutes.toString().padLeft(2, '0')),
                          const SizedBox(width: 10),
                          _countTile('SEC', seconds.toString().padLeft(2, '0')),
                        ],
                      ),
                    ),
                    const Spacer(),
                    NeonActionButton(
                      icon: Icons.notifications_active_rounded,
                      label: state.t(
                        'Get Launch Alert on WhatsApp',
                        'లాంచ్ అలర్ట్ వాట్సాప్‌లో పొందండి',
                      ),
                      onPressed: () => ApiService.openWhatsApp(
                        state.siteData.settings.whatsappPhone,
                        '${state.siteData.settings.whatsappGreeting}\n'
                        '🎉 Please notify me when KSR Coconuts is live on Google Play Store!',
                      ),
                    ),
                    if (widget.countdown.allowDismiss) ...[
                      const SizedBox(height: 8),
                      PressScale(
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            state.t('Explore App Now', 'యాప్ చూడండి'),
                            style: const TextStyle(
                              color: Color(0xFFA7F45D),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _countTile(String label, String value) {
    return Expanded(
      child: NeonBorderCard(
        active: true,
        borderRadius: 18,
        backgroundColor: Colors.black.withValues(alpha: 0.42),
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w900,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFA7F45D),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
