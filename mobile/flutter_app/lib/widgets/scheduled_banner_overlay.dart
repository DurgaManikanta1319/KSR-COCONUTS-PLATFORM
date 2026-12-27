import 'package:flutter/material.dart';
import '../models/site_models.dart';
import '../services/api_service.dart';
import 'animated_widgets.dart';
import 'ksr_buddy.dart';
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
    final title = state.isTelugu ? banner.titleTe : banner.titleEn;
    final message = state.isTelugu ? banner.messageTe : banner.messageEn;

    final outerGradient = isNight
        ? const [Color(0xFF060E18), Color(0xFF0C2233), Color(0xFF103329)]
        : const [Color(0xFF5FA8D3), Color(0xFF7BC96F), Color(0xFF3E8E41)];

    final cardBg = isNight ? const Color(0xFF0D1D28) : const Color(0xFFF7FAEE);
    final cardBorder = isNight
        ? const Color(0xFF38BDF8).withValues(alpha: 0.65)
        : const Color(0xFF7BC96F);
    final primaryText = isNight ? Colors.white : const Color(0xFF0F2E1A);
    final secondaryText = isNight ? Colors.white70 : const Color(0xFF2D4B36);
    final pillBg = isNight ? const Color(0xFF163247) : const Color(0xFFD6F4AE);
    final pillBorder = isNight
        ? const Color(0xFF38BDF8).withValues(alpha: 0.5)
        : const Color(0xFF8BD45E);
    final pillText = isNight ? const Color(0xFF93C5FD) : const Color(0xFF174A22);

    return Scaffold(
      body: Particles(
        type: isNight ? ParticleType.drops : ParticleType.leaves,
        count: 14,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: outerGradient,
            ),
          ),
          child: SafeArea(  
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
              child: Column(
                children: [
                  // Top KSR Brand Header
                  FadeSlideIn(
                    child: Column(
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isNight
                                  ? const Color(0xFF38BDF8)
                                  : Colors.white,
                              width: 2.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.22),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/logo.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'KSR COCONUTS™',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.45),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isNight
                                ? const Color(0xFF0B2538)
                                : const Color(0xFF103F1D),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isNight
                                  ? const Color(0xFF38BDF8)
                                      .withValues(alpha: 0.45)
                                  : const Color(0xFF8CE06C)
                                      .withValues(alpha: 0.6),
                            ),
                          ),
                          child: Text(
                            state.t(
                              'FRESH FARM COCONUTS',
                              'తాజా తోట కొబ్బరికాయలు',
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Main Buddy-Themed Card
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 120),
                    child: Container(
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: cardBorder, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: (isNight
                                    ? const Color(0xFF38BDF8)
                                    : const Color(0xFF1B5E20))
                                .withValues(alpha: 0.28),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.bottomCenter,
                              children: [
                                // Hero Coconut + Buddy Visual
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(22),
                                  child: SizedBox(
                                    height: 176,
                                    width: double.infinity,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        KsrImage(
                                          path: isNight
                                              ? 'assets/images/farm_orchard.png'
                                              : 'assets/images/fresh_tender_coconut.png',
                                          fit: BoxFit.cover,
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: isNight
                                                  ? [
                                                      const Color(0xAA071426),
                                                      const Color(0x660B253A),
                                                    ]
                                                  : [
                                                      Colors.black
                                                          .withValues(alpha: 0.05),
                                                      Colors.black
                                                          .withValues(alpha: 0.25),
                                                    ],
                                            ),
                                          ),
                                        ),
                                        // Buddy Mascot waving in hero frame
                                        Positioned(
                                          left: 10,
                                          bottom: 18,
                                          child: KsrFloatBob(
                                            distance: 4,
                                            child: Image.asset(
                                              'assets/images/coconut_buddy.png',
                                              height: 106,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                        if (isNight)
                                          Positioned(
                                            top: 12,
                                            right: 12,
                                            child: Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: const Color(0xFF0F2942)
                                                    .withValues(alpha: 0.85),
                                                border: Border.all(
                                                  color: const Color(0xFF93C5FD)
                                                      .withValues(alpha: 0.6),
                                                ),
                                              ),
                                              child: const Icon(
                                                Icons.nights_stay_rounded,
                                                color: Color(0xFFBAE6FD),
                                                size: 22,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                // Overlapping Time Pill
                                Positioned(
                                  bottom: -14,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: pillBg,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: pillBorder,
                                        width: 1.4,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.14),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isNight
                                              ? Icons.bedtime_rounded
                                              : Icons.wb_sunny_rounded,
                                          size: 15,
                                          color: pillText,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          isNight
                                              ? '${state.t('Night Hours', 'రాత్రి సమయం')} • ${banner.startTime} - ${banner.endTime}'
                                              : '${state.t('Early Morning Fresh', 'ఉదయం తాజా పంట')} • ${banner.startTime} - ${banner.endTime}',
                                          style: TextStyle(
                                            color: pillText,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 26),

                          // Time Headline + Green/Night Ribbon Banner
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      isNight
                                          ? Icons.auto_awesome_rounded
                                          : Icons.eco_rounded,
                                      color: isNight
                                          ? const Color(0xFF38BDF8)
                                          : const Color(0xFF3B9E28),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isNight
                                          ? state.t(
                                              'NIGHT PRE-BOOKING',
                                              'రాత్రి ప్రీ-బుకింగ్',
                                            )
                                          : '5:30 AM',
                                      style: TextStyle(
                                        color: primaryText,
                                        fontSize: isNight ? 20 : 28,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: isNight
                                          ? const [
                                              Color(0xFF0E4A6F),
                                              Color(0xFF1D4ED8),
                                            ]
                                          : const [
                                              Color(0xFF0A6A18),
                                              Color(0xFF1A8E28),
                                            ],
                                    ),
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: [
                                      BoxShadow(
                                        color: (isNight
                                                ? const Color(0xFF38BDF8)
                                                : const Color(0xFF1A8E28))
                                            .withValues(alpha: 0.35),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    title,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w900,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  message,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: secondaryText,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                // Location Pill
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isNight
                                        ? Colors.white.withValues(alpha: 0.08)
                                        : const Color(0xFFEAF4DF),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: isNight
                                          ? Colors.white24
                                          : const Color(0xFFC5E1A5),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const KsrBuddySvg(
                                        KsrBuddyIcon.location,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        state.t(
                                          'Ethakota, East Godavari',
                                          'ఈతకోట, తూర్పు గోదావరి',
                                        ),
                                        style: TextStyle(
                                          color: primaryText,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Primary CTA Button
                                PressScale(
                                  child: InkWell(
                                    onTap: () => ApiService.openWhatsApp(
                                      state.siteData.settings.whatsappPhone,
                                      '${state.siteData.settings.whatsappGreeting}\n'
                                      '${isNight ? '🌙 Pre-booking for morning delivery:' : '☀️ Early morning fresh coconut order:'}',
                                    ),
                                    borderRadius: BorderRadius.circular(28),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: isNight
                                              ? const [
                                                  Color(0xFF0284C7),
                                                  Color(0xFF1D4ED8),
                                                ]
                                              : const [
                                                  Color(0xFF0D7A1E),
                                                  Color(0xFF064E12),
                                                ],
                                        ),
                                        borderRadius: BorderRadius.circular(28),
                                        border: Border.all(
                                          color: isNight
                                              ? const Color(0xFF7DD3FC)
                                              : const Color(0xFFA7F45D),
                                          width: 1.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: (isNight
                                                    ? const Color(0xFF38BDF8)
                                                    : const Color(0xFF1A8E28))
                                                .withValues(alpha: 0.35),
                                            blurRadius: 12,
                                            offset: const Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          KsrBuddySvg(
                                            isNight
                                                ? KsrBuddyIcon.calendar
                                                : KsrBuddyIcon.market,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 10),
                                          Flexible(
                                            child: Text(
                                              isNight
                                                  ? state.t(
                                                      'Pre-Book Morning Delivery',
                                                      'ఉదయం డెలివరీ బుక్ చేయండి',
                                                    )
                                                  : state.t(
                                                      'Order Fresh Harvest Now',
                                                      'తాజా పంట ఆర్డర్ చేయండి',
                                                    ),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.chevron_right_rounded,
                                            color: Colors.white,
                                            size: 22,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                if (banner.allowDismiss) ...[
                                  const SizedBox(height: 10),
                                  PressScale(
                                    child: OutlinedButton(
                                      onPressed: onDismiss,
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: primaryText,
                                        side: BorderSide(
                                          color: isNight
                                              ? const Color(0xFF38BDF8)
                                                  .withValues(alpha: 0.6)
                                              : const Color(0xFF2E7D32),
                                          width: 1.4,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(24),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                          vertical: 11,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            state.t(
                                              'Continue to App',
                                              'యాప్‌లోకి వెళ్ళండి',
                                            ),
                                            style: TextStyle(
                                              color: primaryText,
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 16,
                                            color: primaryText,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Bottom Scenic Orchard & Coconut Basket Strip
                          SizedBox(
                            height: 86,
                            width: double.infinity,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Opacity(
                                  opacity: isNight ? 0.55 : 0.85,
                                  child: Image.asset(
                                    'assets/images/farm_orchard.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        cardBg,
                                        cardBg.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 12,
                                  bottom: 4,
                                  child: Image.asset(
                                    'assets/images/wholesale_basket_new.png',
                                    height: 68,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
