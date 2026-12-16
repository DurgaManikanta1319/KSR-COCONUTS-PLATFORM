import 'package:flutter/material.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/shared_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageCtrl = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final slides = [
      (
        'assets/images/farm_orchard.png',
        state.t('5:30 AM Ethakota Harvest', 'ఉదయం 5:30 ఈతకోట పంట'),
        state.t(
          'Fresh tender coconuts, pooja coconuts, copra & cold-pressed oil harvested daily from our coastal Godavari orchards.',
          'మా గోదావరి తోటల నుండి ప్రతిరోజూ ఉదయాన్నే కోసిన తాజా కొబ్బరి బొండాలు, నూనె మరియు కురిడీ.',
        ),
        Icons.wb_sunny_rounded,
      ),
      (
        'assets/images/fresh_tender_coconut.png',
        state.t('Instant UPI & WhatsApp', 'తక్షణ UPI & వాట్సాప్ ఆర్డర్'),
        state.t(
          'Build your harvest bag, pay directly via PhonePe/GPay/Paytm QR or book on WhatsApp with digital receipts.',
          'సులభంగా బ్యాగ్‌లో చేర్చి PhonePe/GPay/Paytm ద్వారా చెల్లించండి లేదా వాట్సాప్‌లో ఆర్డర్ చేయండి.',
        ),
        Icons.qr_code_2_rounded,
      ),
      (
        'assets/images/wholesale_basket_new.png',
        state.t('Daily Morning Subscriptions', 'రోజువారీ ఉదయం సబ్‌స్క్రిప్షన్'),
        state.t(
          'Subscribe to 7, 15, or 30-day morning tender coconut plans and save up to 10% with doorstep delivery.',
          '7, 15 లేదా 30 రోజుల ఉదయం కొబ్బరి ప్లాన్లతో 10% వరకు ఆదా చేసుకోండి.',
        ),
        Icons.wb_twilight_rounded,
      ),
    ];

    final isLast = _page == slides.length - 1;

    return Scaffold(
      body: Particles(
        type: ParticleType.leaves,
        count: 14,
        child: SafeArea(
          child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const KsrImage(
                        path: 'assets/images/app_icon.png',
                        width: 34,
                        height: 34,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      const SizedBox(width: 8),
                      Text('KSR Coconuts', style: tt.titleLarge),
                    ],
                  ),
                  TextButton(
                    onPressed: widget.onComplete,
                    child: Text(state.t('Skip', 'దాటవేయండి')),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageCtrl,
                itemCount: slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (ctx, i) {
                  final s = slides[i];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: cs.outline),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                KsrImage(path: s.$1),
                                Positioned(
                                  top: 16,
                                  left: 16,
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: cs.primary,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(s.$4, color: cs.onPrimary, size: 22),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          s.$2,
                          textAlign: TextAlign.center,
                          style: tt.headlineMedium,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          s.$3,
                          textAlign: TextAlign.center,
                          style: tt.bodyMedium?.copyWith(height: 1.5),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Row(
                children: [
                  Row(
                    children: List.generate(slides.length, (i) {
                      final active = _page == i;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.only(right: 6),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? cs.primary : cs.outline,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    }),
                  ),
                  const Spacer(),
                  BouncyTap(
                    onTap: () {
                      if (isLast) {
                        widget.onComplete();
                      } else {
                        _pageCtrl.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                      decoration: BoxDecoration(
                        color: cs.primary,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          Text(
                            isLast
                                ? state.t('Get Started', 'ప్రారంభించండి')
                                : state.t('Next', 'తరువాత'),
                            style: TextStyle(
                              color: cs.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(Icons.arrow_forward_rounded, color: cs.onPrimary, size: 18),
                        ],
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
    );
  }
}
