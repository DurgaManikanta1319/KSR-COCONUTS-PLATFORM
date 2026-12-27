import 'package:flutter/material.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/ksr_buddy.dart';
import '../widgets/shared_widgets.dart';

class _TourSlide {
  final KsrBuddyRole role;
  final KsrBuddyMood mood;
  final KsrBuddyIcon svgIcon;
  final String badgeEn;
  final String badgeTe;
  final String titleEn;
  final String titleTe;
  final String descEn;
  final String descTe;
  final List<String> tipsEn;
  final List<String> tipsTe;

  const _TourSlide({
    required this.role,
    required this.mood,
    required this.svgIcon,
    required this.badgeEn,
    required this.badgeTe,
    required this.titleEn,
    required this.titleTe,
    required this.descEn,
    required this.descTe,
    required this.tipsEn,
    required this.tipsTe,
  });
}

const List<_TourSlide> _tourSlides = [
  _TourSlide(
    role: KsrBuddyRole.discover,
    mood: KsrBuddyMood.wave,
    svgIcon: KsrBuddyIcon.home,
    badgeEn: '1. DISCOVER & AI BUDDY',
    badgeTe: '1. హోమ్ & AI బడ్డీ',
    titleEn: 'Welcome! I am KSR Buddy',
    titleTe: 'స్వాగతం! నేను మీ KSR బడ్డీ',
    descEn: 'Your friendly coconut guide! Check live 5:30 AM harvest rates, seasonal greetings, and chat with AI Buddy anytime.',
    descTe: 'ప్రతిరోజూ ఉదయం 5:30 తాజా ధరలు చూడండి మరియు ఎప్పుడైనా AI బడ్డీతో మాట్లాడండి.',
    tipsEn: [
      'Live Sync indicator shows real-time MongoDB prices',
      'Tap Ask AI Buddy for instant coconut & order help',
      'Check Bell icon for harvest & price-drop alerts',
    ],
    tipsTe: [
      'లైవ్ సింక్ ద్వారా తాజా ధరలు తక్షణమే కనిపిస్తాయి',
      'సహాయం కోసం Ask AI Buddy పై ట్యాప్ చేయండి',
      'అలర్ట్‌ల కోసం బెల్ ఐకాన్ చూడండి',
    ],
  ),
  _TourSlide(
    role: KsrBuddyRole.market,
    mood: KsrBuddyMood.happy,
    svgIcon: KsrBuddyIcon.market,
    badgeEn: '2. FARM MARKET',
    badgeTe: '2. ఫార్మ్ మార్కెట్',
    titleEn: 'Fresh Ethakota Coconuts',
    titleTe: 'తాజా ఈతకోట కొబ్బరికాయలు',
    descEn: 'Explore Tender, Mature, Dry coconuts & Cold-Pressed Oil harvested fresh every morning.',
    descTe: 'ప్రతి ఉదయం తాజాగా కోసిన కొబ్బరి బొండాలు, ముదిరిన కాయలు, ఎండు కొబ్బరి & నూనె కొనండి.',
    tipsEn: [
      'Search, filter & sort products in seconds',
      'Tap the heart icon to save your favorites',
      'View per-piece rates clearly before adding to bag',
    ],
    tipsTe: [
      'సెర్చ్, ఫిల్టర్ & సార్ట్‌తో త్వరగా కనుగొనండి',
      'ఇష్టమైన ఉత్పత్తులను హార్ట్ ఐకాన్‌తో సేవ్ చేయండి',
      'ప్రతి పీస్ ధరను స్పష్టంగా చూడండి',
    ],
  ),
  _TourSlide(
    role: KsrBuddyRole.bag,
    mood: KsrBuddyMood.excited,
    svgIcon: KsrBuddyIcon.bag,
    badgeEn: '3. HARVEST BAG & COINS',
    badgeTe: '3. హార్వెస్ట్ బ్యాగ్ & నాణేలు',
    titleEn: 'Easy Bag, Coins & Fast Pay',
    titleTe: 'సులభమైన బ్యాగ్ & తక్షణ చెల్లింపు',
    descEn: 'Select your delivery zone, apply coupons or Buddy Coins (1 Coin = ₹1), and pay via Cashfree, UPI QR, or WhatsApp.',
    descTe: 'డెలివరీ జోన్ ఎంచుకోండి, కూపన్లు లేదా బడ్డీ నాణేలు వాడి Cashfree/UPI ద్వారా చెల్లించండి.',
    tipsEn: [
      'Earn Buddy Coins on every paid order',
      'Invite friends via WhatsApp for +25 bonus coins',
      'Download or share coconut-themed receipts in My Orders',
    ],
    tipsTe: [
      'ప్రతి ఆర్డర్‌పై బడ్డీ నాణేలు సంపాదించండి',
      'స్నేహితులను ఆహ్వానించి +25 నాణేలు పొందండి',
      'మై ఆర్డర్స్‌లో రసీదులను షేర్ చేయండి',
    ],
  ),
  _TourSlide(
    role: KsrBuddyRole.bulk,
    mood: KsrBuddyMood.celebration,
    svgIcon: KsrBuddyIcon.bulk,
    badgeEn: '4. BULK & EVENTS',
    badgeTe: '4. బల్క్ & ఈవెంట్స్',
    titleEn: 'Weddings, Temples & Wholesale',
    titleTe: 'పెళ్లిళ్లు, దేవాలయాలు & హోల్‌సేల్',
    descEn: 'Need 100 to 10,000+ coconuts? Request custom wholesale quotes for weddings, temples, juice bars & oil mills.',
    descTe: 'పెళ్లిళ్లు, దేవాలయాలు, జ్యూస్ షాపులు & ఆయిల్ మిల్లుల కోసం హోల్‌సేల్ కోట్‌లు పొందండి.',
    tipsEn: [
      'Pick event type and quantity chip in one tap',
      'Submit directly or send instant WhatsApp quote',
      '1-day advance scheduling for bulk dispatches',
    ],
    tipsTe: [
      'ఈవెంట్ మరియు పరిమాణాన్ని సులభంగా ఎంచుకోండి',
      'తక్షణ వాట్సాప్ కోట్‌ను పంపండి',
      'బల్క్ ఆర్డర్లకు ముందురోజు షెడ్యూల్ సౌకర్యం',
    ],
  ),
  _TourSlide(
    role: KsrBuddyRole.farm,
    mood: KsrBuddyMood.love,
    svgIcon: KsrBuddyIcon.farm,
    badgeEn: '5. FARM, TEAM & HELP CENTER',
    badgeTe: '5. తోట, బృందం & సహాయం',
    titleEn: 'Orchard Tour & Buddy Support',
    titleTe: 'తోట సమాచారం & బడ్డీ సహాయం',
    descEn: 'Visit our Ethakota orchard gallery, meet our Team & QA crew, or open Buddy Settings & Help Center anytime from the top bar.',
    descTe: 'ఈతకోట తోట గ్యాలరీ, మా బృందాన్ని చూడండి లేదా టాప్ బార్ నుండి బడ్డీ సెట్టింగ్స్ & హెల్ప్ సెంటర్ తెరవండి.',
    tipsEn: [
      'Tap the Buddy Gear icon at the top for Settings & Coins',
      'Switch Light/Dark Palm theme & English/Telugu anytime',
      'Use Help Center to call, WhatsApp, or send feedback',
    ],
    tipsTe: [
      'సెట్టింగ్స్ కోసం టాప్ బార్‌లోని బడ్డీ గేర్ ఐకాన్ నొక్కండి',
      'లైట్/డార్క్ థీమ్ & తెలుగు/ఇంగ్లీష్ మార్చుకోండి',
      'సహాయం కోసం హెల్ప్ సెంటర్‌ను ఉపయోగించండి',
    ],
  ),
];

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
    final isDark = state.isDark;
    final cardBg = isDark ? const Color(0xFF073B25) : const Color(0xFFD8EEDC);
    final textColor = isDark ? const Color(0xFFF3F9E9) : const Color(0xFF073B25);
    final subColor = isDark ? Colors.white70 : const Color(0xFF23523B);
    final isLast = _page == _tourSlides.length - 1;

    return Scaffold(
      body: Particles(
        type: ParticleType.leaves,
        count: 14,
        child: SafeArea(
          child: Column(
            children: [
              // Top bar: Brand + Language + Skip
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 12, 4),
                child: Row(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/images/logo.jpg',
                        width: 36,
                        height: 36,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const KsrImage(
                          path: 'assets/images/app_icon.png',
                          width: 36,
                          height: 36,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.t('Buddy App Tour', 'బడ్డీ యాప్ టూర్'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: state.setLanguage,
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'en', child: Text('English (EN)')),
                        PopupMenuItem(value: 'te', child: Text('తెలుగు (Telugu)')),
                        PopupMenuItem(value: 'hi', child: Text('हिंदी (Hindi)')),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              state.languageLabel,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: textColor,
                              ),
                            ),
                            Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: textColor),
                          ],
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onComplete,
                      child: Text(
                        state.t('Skip', 'దాటవేయండి'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF35C978),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Tour Pages
              Expanded(
                child: PageView.builder(
                  controller: _pageCtrl,
                  itemCount: _tourSlides.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (ctx, i) {
                    final s = _tourSlides[i];
                    final tips = state.isTelugu ? s.tipsTe : s.tipsEn;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                      child: NeonBorderCard(
                        active: true,
                        backgroundColor: cardBg,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: const Color(0xFF35C978).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFF35C978)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  KsrBuddySvg(s.svgIcon, size: 18),
                                  const SizedBox(width: 6),
                                  Text(
                                    state.t(s.badgeEn, s.badgeTe),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: textColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            KsrBuddyAvatar(
                              role: s.role,
                              mood: s.mood,
                              size: 96,
                            ),
                            const SizedBox(height: 18),
                            Text(
                              state.t(s.titleEn, s.titleTe),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              state.t(s.descEn, s.descTe),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: subColor,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF052B1B)
                                    : const Color(0xFFF3F9E9),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFF35C978).withValues(alpha: 0.45),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (final tip in tips)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const KsrBuddySvg(KsrBuddyIcon.success, size: 16),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              tip,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w700,
                                                color: textColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bottom Progress & Navigation
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
                child: Row(
                  children: [
                    if (_page > 0)
                      TextButton.icon(
                        onPressed: () {
                          _pageCtrl.previousPage(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                          );
                        },
                        icon: Icon(Icons.arrow_back_rounded, size: 18, color: textColor),
                        label: Text(
                          state.t('Back', 'వెనుకకు'),
                          style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
                        ),
                      )
                    else
                      const SizedBox(width: 8),
                    const Spacer(),
                    Row(
                      children: List.generate(_tourSlides.length, (i) {
                        final active = _page == i;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.only(right: 6),
                          width: active ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active
                                ? const Color(0xFF35C978)
                                : const Color(0xFF35C978).withValues(alpha: 0.3),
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
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF35C978), Color(0xFF073B25)],
                          ),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFFDFFF00)
                                : const Color(0xFFE8FF70),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isLast
                                  ? state.t('Start Exploring', 'ప్రారంభించండి')
                                  : state.t('Next', 'తర్వాత'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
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
