import 'package:flutter/material.dart';
import '../models/site_models.dart';
import '../services/api_service.dart';
import 'animated_widgets.dart';
import 'shared_widgets.dart';

class ScheduledBannerOverlay extends StatelessWidget {
  final ScheduledBanner banner;
  final bool isNight;
  final VoidCallback onDismiss;

  const ScheduledBannerOverlay({
    super.key,
    required this.banner,
    required this.isNight,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tt = Theme.of(context).textTheme;
    final title = state.isTelugu ? banner.titleTe : banner.titleEn;
    final message = state.isTelugu ? banner.messageTe : banner.messageEn;

    final bgColors = isNight
        ? const [Color(0xFF070E17), Color(0xFF0F1F2E), Color(0xFF142B26)]
        : const [Color(0xFF0E2F20), Color(0xFF1A4D35), Color(0xFF2D6E48)];

    final accent = isNight ? const Color(0xFF93C5FD) : const Color(0xFFA7F45D);

    return Scaffold(
      body: Particles(
        type: isNight ? ParticleType.drops : ParticleType.leaves,
        count: 14,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: bgColors,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  FadeSlideIn(
                    child: NeonBorderCard(
                      active: true,
                      borderRadius: 28,
                      backgroundColor: Colors.black.withValues(alpha: 0.35),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isNight)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: const KsrImage(
                                path: 'assets/images/fresh_tender_coconut.png',
                                height: 150,
                                width: double.infinity,
                              ),
                            )
                          else
                            Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: accent.withValues(alpha: 0.14),
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Icon(
                                Icons.nights_stay_rounded,
                                size: 42,
                                color: accent,
                              ),
                            ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isNight
                                      ? Icons.bedtime_rounded
                                      : Icons.wb_twilight_rounded,
                                  size: 14,
                                  color: accent,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isNight
                                      ? '${state.t('Night Hours', 'రాత్రి సమయం')} • ${banner.startTime} - ${banner.endTime}'
                                      : '${state.t('Early Morning Fresh', 'ఉదయం తాజా పంట')} • ${banner.startTime} - ${banner.endTime}',
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: tt.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontSize: 22,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            message,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13.5,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 22),
                          NeonActionButton(
                            icon: Icons.chat_rounded,
                            label: isNight
                                ? state.t(
                                    'Pre-Book Morning Delivery',
                                    'ఉదయం డెలివరీ బుక్ చేయండి',
                                  )
                                : state.t(
                                    'Order Fresh Harvest Now',
                                    'తాజా పంట ఆర్డర్ చేయండి',
                                  ),
                            onPressed: () => ApiService.openWhatsApp(
                              state.siteData.settings.whatsappPhone,
                              '${state.siteData.settings.whatsappGreeting}\n'
                              '${isNight ? '🌙 Pre-booking for morning delivery:' : '☀️ Early morning fresh coconut order:'}',
                            ),
                          ),
                          if (banner.allowDismiss) ...[
                            const SizedBox(height: 10),
                            PressScale(
                              child: TextButton(
                                onPressed: onDismiss,
                                child: Text(
                                  state.t(
                                    'Continue to App',
                                    'యాప్‌లోకి వెళ్ళండి',
                                  ),
                                  style: TextStyle(
                                    color: accent,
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
                  const Spacer(flex: 3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
