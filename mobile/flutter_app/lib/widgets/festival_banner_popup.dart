import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/site_models.dart';
import '../services/api_service.dart';
import '../services/sound_service.dart';
import 'animated_widgets.dart';
import 'shared_widgets.dart';

/// Displays an animated festival / promotional banner popup from the Admin Panel.
Future<void> showFestivalBannerPopup(
  BuildContext context,
  FestivalBanner banner,
) async {
  await showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Festival Offer',
    barrierColor: Colors.black.withValues(alpha: 0.72),
    transitionDuration: const Duration(milliseconds: 360),
    pageBuilder: (ctx, anim, secondaryAnim) => _FestivalBannerDialog(banner: banner),
    transitionBuilder: (ctx, anim, secondaryAnim, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _FestivalBannerDialog extends StatelessWidget {
  final FestivalBanner banner;

  const _FestivalBannerDialog({required this.banner});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final title = state.isTelugu ? banner.titleTe : banner.titleEn;
    final subtitle = state.isTelugu ? banner.subtitleTe : banner.subtitleEn;
    final cta = state.isTelugu ? banner.ctaTextTe : banner.ctaTextEn;
    final imagePath = banner.imageUrl.trim().isNotEmpty
        ? banner.imageUrl.trim()
        : 'assets/images/banners/festival.png';

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: NeonBorderCard(
            active: true,
            borderRadius: 26,
            backgroundColor: cs.surface,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Particles(
                type: ParticleType.confetti,
                count: 16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Banner Image + Badge + Close Button
                    Stack(
                      children: [
                        SizedBox(
                          height: 165,
                          width: double.infinity,
                          child: KsrImage(
                            path: imagePath,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.28),
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.65),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 10,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF143D2B).withValues(alpha: 0.90),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFA7F45D).withValues(alpha: 0.7),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 13,
                                  color: Color(0xFFA7F45D),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  banner.badgeText,
                                  style: const TextStyle(
                                    color: Color(0xFFA7F45D),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.52),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Content
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 50),
                            child: Text(
                              title,
                              textAlign: TextAlign.center,
                              style: tt.headlineMedium?.copyWith(fontSize: 20),
                            ),
                          ),
                          if (subtitle.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            FadeSlideIn(
                              delay: const Duration(milliseconds: 100),
                              child: Text(
                                subtitle,
                                textAlign: TextAlign.center,
                                style: tt.bodyMedium?.copyWith(
                                  color: cs.onSurface.withValues(alpha: 0.78),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                          if (banner.offerCode.trim().isNotEmpty) ...[
                            const SizedBox(height: 14),
                            FadeSlideIn(
                              delay: const Duration(milliseconds: 140),
                              child: PressScale(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () {
                                    final code = banner.offerCode.trim();
                                    Clipboard.setData(ClipboardData(text: code));
                                    state.applyCoupon(code);
                                    SoundService.success();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          state.t(
                                            'Offer code $code copied & applied!',
                                            'ఆఫర్ కోడ్ $code కాపీ & అప్లై అయింది!',
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cs.primary.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: cs.primary.withValues(alpha: 0.4),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.local_offer_rounded,
                                          size: 16,
                                          color: cs.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          banner.offerCode.trim(),
                                          style: TextStyle(
                                            color: cs.primary,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.1,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(
                                          Icons.copy_rounded,
                                          size: 14,
                                          color: cs.primary.withValues(alpha: 0.7),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          NeonActionButton(
                            icon: Icons.chat_rounded,
                            label: cta,
                            onPressed: () {
                              Navigator.of(context).pop();
                              final msg =
                                  '${state.siteData.settings.whatsappGreeting}\n'
                                  '🎉 *${banner.titleEn}*\n'
                                  '${banner.offerCode.isNotEmpty ? 'Offer Code: ${banner.offerCode}\n' : ''}'
                                  'I would like to claim this festival offer!';
                              ApiService.openWhatsApp(
                                state.siteData.settings.whatsappPhone,
                                msg,
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              state.setTab(1);
                            },
                            child: Text(
                              state.t('Browse Market', 'మార్కెట్ చూడండి'),
                              style: TextStyle(
                                color: cs.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
