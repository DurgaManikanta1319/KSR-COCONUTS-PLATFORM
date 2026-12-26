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
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final isLiveNow = _remaining == Duration.zero;
    const lime = Color(0xFFA7F45D);

    final days = _remaining.inDays;
    final hours = _remaining.inHours % 24;
    final minutes = _remaining.inMinutes % 60;
    final seconds = _remaining.inSeconds % 60;

    return Scaffold(
      backgroundColor: const Color(0xFF062712),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Clean deep-emerald gradient backdrop (no busy photo text bleed)
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (context, child) {
              final scale = reducedMotion ? 1.0 : 1.0 + (_bgCtrl.value * 0.04);
              return Transform.scale(scale: scale, child: child);
            },
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF05200E),
                    Color(0xFF0A3B1B),
                    Color(0xFF0E4D24),
                    Color(0xFF04180A),
                  ],
                ),
              ),
            ),
          ),
          // Deep emerald gradient wash
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.25, 0.72, 1.0],
                  colors: [
                    const Color(0xFF062812).withValues(alpha: 0.78),
                    const Color(0xFF073316).withValues(alpha: 0.90),
                    const Color(0xFF062912).withValues(alpha: 0.88),
                    const Color(0xFF041A0B).withValues(alpha: 0.96),
                  ],
                ),
              ),
            ),
          ),

          Particles(
            type: ParticleType.confetti,
            count: 20,
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                child: Column(
                  children: [
                    if (widget.countdown.allowDismiss)
                      Align(
                        alignment: Alignment.topRight,
                        child: PressScale(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.35),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.55),
                                  width: 1.2,
                                ),
                              ),
                              child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 2),

                    // Glowing Rounded-Square KSR Emblem
                    FadeSlideIn(
                      child: Container(
                        width: 98,
                        height: 98,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: lime.withValues(alpha: 0.55),
                              blurRadius: 24,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/images/logo.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              Image.asset('assets/images/app_icon.png', fit: BoxFit.cover),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Gold GOOGLE PLAY STORE LAUNCH Pill
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 60),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFDE047), Color(0xFFEAB308), Color(0xFFFACC15)],
                          ),
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFEAB308).withValues(alpha: 0.4),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.play_arrow_rounded, size: 18, color: Color(0xFF082E15)),
                            SizedBox(width: 5),
                            Text(
                              'GOOGLE PLAY STORE LAUNCH',
                              style: TextStyle(
                                color: Color(0xFF082E15),
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Headline
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 100),
                      child: Text(
                        isLiveNow
                            ? '🎉 HAPPY NEW YEAR! WE ARE LIVE!'
                            : 'KSR COCONUTS™',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                          shadows: [Shadow(color: Colors.black45, blurRadius: 10)],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(width: 44, height: 1.5, color: lime.withValues(alpha: 0.6)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            isLiveNow ? 'AVAILABLE ON' : 'IS LIVE ON',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ),
                        Container(width: 44, height: 1.5, color: lime.withValues(alpha: 0.6)),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Lime Ribbon Banner
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 120),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF84CC16), Color(0xFFBEF264), Color(0xFF84CC16)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: lime.withValues(alpha: 0.4),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.shop_rounded, color: Color(0xFF082E15), size: 20),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                isLiveNow ? 'PLAY STORE NOW!' : widget.countdown.headlineEn,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF082E15),
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Subtext Date Pill
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 150),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: lime.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 13, color: lime),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                widget.countdown.subtextEn,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFFEAF7EB),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 4 Glowing Countdown Tiles
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 190),
                      child: Row(
                        children: [
                          _countTile(
                            Icons.calendar_today_rounded,
                            'DAYS',
                            days.toString().padLeft(2, '0'),
                          ),
                          const SizedBox(width: 8),
                          _countTile(
                            Icons.access_time_rounded,
                            'HRS',
                            hours.toString().padLeft(2, '0'),
                          ),
                          const SizedBox(width: 8),
                          _countTile(
                            Icons.hourglass_bottom_rounded,
                            'MIN',
                            minutes.toString().padLeft(2, '0'),
                          ),
                          const SizedBox(width: 8),
                          _countTile(
                            Icons.bolt_rounded,
                            'SEC',
                            seconds.toString().padLeft(2, '0'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Coconut Buddy Celebration Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipOval(
                          child: Image.asset(
                            'assets/images/coconut_buddy.png',
                            width: 78,
                            height: 78,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // WhatsApp Launch Alert Pill
                    KsrPulseGlow(
                      child: PressScale(
                        child: KsrShimmerSweep(
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => ApiService.openWhatsApp(
                              state.siteData.settings.whatsappPhone,
                              '${state.siteData.settings.whatsappGreeting}\n'
                              '🎉 Please notify me when KSR Coconuts is live on Google Play Store!',
                            ),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF2E9E40), Color(0xFF65A30D)],
                                ),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: lime.withValues(alpha: 0.75), width: 1.3),
                                boxShadow: [
                                  BoxShadow(
                                    color: lime.withValues(alpha: 0.28),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.chat_rounded, color: Colors.white, size: 20),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      state.t(
                                        'Get Launch Alert on WhatsApp',
                                        'లాంచ్ అలర్ట్ వాట్సాప్‌లో పొందండి',
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: lime,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.chevron_right_rounded,
                                      color: Color(0xFF082E15),
                                      size: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (widget.countdown.allowDismiss) ...[
                      const SizedBox(height: 10),
                      PressScale(
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(width: 30, height: 1, color: lime.withValues(alpha: 0.5)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  state.t('Explore App Now', 'యాప్ చూడండి'),
                                  style: const TextStyle(
                                    color: lime,
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Container(width: 30, height: 1, color: lime.withValues(alpha: 0.5)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _countTile(IconData icon, String label, String value) {
    const lime = Color(0xFFA7F45D);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF135C2A), Color(0xFF083216)],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: lime.withValues(alpha: 0.72), width: 1.4),
          boxShadow: [
            BoxShadow(
              color: lime.withValues(alpha: 0.18),
              blurRadius: 12,
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 15, color: lime),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.w900,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFD5F5D8),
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
