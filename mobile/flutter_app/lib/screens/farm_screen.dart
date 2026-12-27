import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/app_update_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/ksr_buddy.dart';
import '../widgets/purly_edit_popup.dart';
import '../widgets/shared_widgets.dart';
import 'app_info_screen.dart';
import 'help_center_screen.dart';
import 'legal_policies_screen.dart';
import 'orders_screen.dart';
import 'settings_screen.dart';

class FarmScreen extends StatelessWidget {
  const FarmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tt = Theme.of(context).textTheme;
    final lang = state.language;
    final data = state.siteData;

    final scaffoldBg = isDark ? const Color(0xFF071A0E) : const Color(0xFFE8FAED);
    final cardBg = isDark
        ? const Color(0xFF0F2D19).withValues(alpha: 0.92)
        : Colors.white.withValues(alpha: 0.97);
    final cardBorder = isDark
        ? const Color(0xFF2E7D32).withValues(alpha: 0.55)
        : const Color(0xFF81C784);
    final dividerColor = isDark
        ? const Color(0xFF2E7D32).withValues(alpha: 0.35)
        : const Color(0xFFA5D6A7);
    final headingColor = isDark ? const Color(0xFFE8FAED) : const Color(0xFF0B3B13);
    final subtextColor = isDark ? const Color(0xFFA7D7B2) : const Color(0xFF1F4D27);
    final accentGreen = isDark ? const Color(0xFF66BB6A) : const Color(0xFF156E25);
    final shadowColor = isDark
        ? const Color(0xFF00E676).withValues(alpha: 0.22)
        : const Color(0xFF00C853).withValues(alpha: 0.18);
    final heroPath = data.settings.heroImage.isNotEmpty
        ? data.settings.heroImage
        : 'assets/images/farm_orchard.png';

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? const [
                          Color(0xFF061A0D),
                          Color(0xFF0B2916),
                          Color(0xFF05130A),
                        ]
                      : const [
                          Color(0xFFECFAEF),
                          Color(0xFFD5F5DD),
                          Color(0xFFEAFBF0),
                        ],
                ),
              ),
            ),
          ),
          Particles(
            type: ParticleType.leaves,
            count: 10,
            child: SafeArea(
              bottom: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 108),
                children: [
                  // Header
                  Row(
                    children: [
                      Tooltip(
                        message: state.t('Back', 'వెనుకకు'),
                        child: InkWell(
                          onTap: () => state.goBackOrHome(),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: cardBg,
                              shape: BoxShape.circle,
                              border: Border.all(color: cardBorder),
                            ),
                            child: Icon(Icons.arrow_back_rounded, color: headingColor, size: 19),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              state.t('Farm & Info', 'తోట & వివరాలు'),
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                color: headingColor,
                              ),
                            ),
                            Text(
                              state.t(
                                'Know Our Farm, Services & Support',
                                'మా తోట, సేవలు & సహాయం గురించి తెలుసుకోండి',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: subtextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 14),

                  KsrBuddyGuideCard(
                    role: KsrBuddyRole.farm,
                    mood: KsrBuddyMood.happy,
                    message: state.t(
                      'Welcome to our Ethakota orchards! Check delivery zones, FAQs & app settings here. 🌿🌴',
                      'మా ఈతకోట తోటలకు స్వాగతం! డెలివరీ ప్రాంతాలు, FAQలు & సెట్టింగ్స్ ఇక్కడ చూడండి. 🌿🌴',
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Founder Story Card
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: cardBorder, width: 1.5),
                      boxShadow: [
                        BoxShadow(color: shadowColor, blurRadius: 14, offset: const Offset(0, 5)),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            KsrImage(
                              path: data.settings.aboutFounderImage.isNotEmpty
                                  ? data.settings.aboutFounderImage
                                  : 'assets/images/ksr_founder.png',
                              width: 96,
                              height: 120,
                              borderRadius: const BorderRadius.all(Radius.circular(16)),
                            ),
                            Container(
                              width: 96,
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A2112).withValues(alpha: 0.85),
                                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                              ),
                              child: Text(
                                state.t(data.settings.aboutBadgeEn, data.settings.aboutBadgeTe),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFD9F2B4),
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.t(data.settings.aboutTitleEn, data.settings.aboutTitleTe),
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w900,
                                  color: headingColor,
                                  height: 1.18,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                state.t(data.settings.aboutStoryEn, data.settings.aboutStoryTe),
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: subtextColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Orchard Gallery
                  if (data.settings.showGallery && data.galleryItems.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _sectionTitle(
                      icon: Icons.eco_rounded,
                      title: state.t('Orchard Gallery', 'తోట చిత్రాలు'),
                      accentGreen: accentGreen,
                      headingColor: headingColor,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 158,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: data.galleryItems.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (ctx, i) {
                          final g = data.galleryItems[i];
                          return GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  opaque: false,
                                  barrierDismissible: true,
                                  barrierColor: Colors.black87,
                                  pageBuilder: (ctx, _, _) => Scaffold(
                                    backgroundColor: Colors.transparent,
                                    body: GestureDetector(
                                      onTap: () => Navigator.pop(ctx),
                                      child: Center(
                                        child: Padding(
                                          padding: const EdgeInsets.all(20),
                                          child: Material(
                                            borderRadius: BorderRadius.circular(22),
                                            clipBehavior: Clip.antiAlias,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Hero(
                                                  tag: 'gallery_${g.src}',
                                                  child: KsrImage(path: g.src, height: 280, width: double.infinity),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets.all(16),
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(g.title.of(lang), style: tt.titleLarge),
                                                      const SizedBox(height: 6),
                                                      Text(g.description.of(lang), style: tt.bodyMedium),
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
                                ),
                              );
                            },
                            child: Container(
                              width: 185,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: cardBorder, width: 1.5),
                                boxShadow: [
                                  BoxShadow(color: shadowColor, blurRadius: 10, offset: const Offset(0, 4)),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Hero(
                                    tag: 'gallery_${g.src}',
                                    child: KsrImage(path: g.src),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withValues(alpha: 0.74),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 10,
                                    right: 10,
                                    bottom: 10,
                                    child: Text(
                                      g.title.of(lang),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                        height: 1.2,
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
                  ],

                  // Delivery Zones & Rates
                  if (data.settings.showDelivery && data.deliveryZones.any((z) => z.showInApp)) ...[
                    const SizedBox(height: 20),
                    _sectionTitle(
                      icon: Icons.local_shipping_rounded,
                      title: state.t('Delivery Zones & Rates', 'డెలివరీ ప్రాంతాలు & ధరలు'),
                      accentGreen: accentGreen,
                      headingColor: headingColor,
                    ),
                    const SizedBox(height: 10),
                    ...data.deliveryZones.where((z) => z.showInApp).map((z) {
                      final minQty = state.minQtyForDeliveryZone(z.key, zone: z);
                      final perPiece = state.perPieceChargeForDeliveryZone(z.key, zone: z);
                      final req = state.orderRequirementForDeliveryZone(z.key, zone: z);
                      final cleanTime = z.timeRange.replaceAll(
                        RegExp(r'\s*\((Order 1 day before|Confirm delivery schedule)\)', caseSensitive: false),
                        '',
                      );
                      final subText = '${z.distance} • $cleanTime\nMin $minQty pcs • $req';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: cardBorder, width: 1.3),
                          boxShadow: [
                            BoxShadow(color: shadowColor, blurRadius: 10, offset: const Offset(0, 3)),
                          ],
                        ),
                        child: Row(
                          children: [
                            const KsrBuddySvg(KsrBuddyIcon.delivery, size: 32),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    z.name.of(lang),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13.5,
                                      color: headingColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    subText,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      height: 1.3,
                                      color: subtextColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1B4D2B) : const Color(0xFFD9F2B4),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '₹$perPiece/pc',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                  color: isDark ? const Color(0xFFC8F7C5) : const Color(0xFF0E4A24),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],

                  // Frequently Asked Questions
                  if (data.settings.showFaq && data.faqs.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _sectionTitle(
                      icon: Icons.help_rounded,
                      title: state.t('Frequently Asked Questions', 'తరచుగా అడిగే ప్రశ్నలు'),
                      accentGreen: accentGreen,
                      headingColor: headingColor,
                    ),
                    const SizedBox(height: 10),
                    ...data.faqs.map((f) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: cardBorder, width: 1.3),
                          boxShadow: [
                            BoxShadow(color: shadowColor, blurRadius: 8, offset: const Offset(0, 3)),
                          ],
                        ),
                        child: Theme(
                          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            shape: const Border(),
                            iconColor: accentGreen,
                            collapsedIconColor: accentGreen,
                            title: Text(
                              f.question.of(lang),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                                color: headingColor,
                              ),
                            ),
                            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  f.answer.of(lang),
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    height: 1.45,
                                    color: subtextColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],

                  // App Settings & Contact
                  const SizedBox(height: 18),
                  _sectionTitle(
                    icon: Icons.settings_rounded,
                    title: state.t('App Settings & Contact', 'యాప్ సెట్టింగ్స్ & సంప్రదింపు'),
                    accentGreen: accentGreen,
                    headingColor: headingColor,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF35C978),
                            foregroundColor: const Color(0xFF073B25),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SettingsScreen()),
                          ),
                          icon: const KsrBuddySvg(KsrBuddyIcon.settings, size: 18),
                          label: Text(
                            state.t('Buddy Settings', 'బడ్డీ సెట్టింగ్స్'),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark ? const Color(0xFF0A472D) : const Color(0xFFE6F7EA),
                            foregroundColor: headingColor,
                            side: const BorderSide(color: Color(0xFF35C978)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const HelpCenterScreen()),
                          ),
                          icon: const KsrBuddySvg(KsrBuddyIcon.chat, size: 18),
                          label: Text(
                            state.t('Help Center', 'సహాయ కేంద్రం'),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Highlighted Saved Customer Profile Card
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _showProfileDialog(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF143C22) : const Color(0xFFF3FAE8),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark ? const Color(0xFF2E7D32) : const Color(0xFFB7E4B6),
                          width: 1.4,
                        ),
                        boxShadow: [
                          BoxShadow(color: shadowColor, blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1B4D2B) : const Color(0xFFD9F2B4),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.person_rounded, color: accentGreen, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.t('Saved Customer Profile', 'నా ప్రొఫైల్ & చిరునామా'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13.5,
                                    color: headingColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.customerName.isNotEmpty
                                      ? '${state.customerName} • ${state.customerPhone}'
                                      : state.t(
                                          'Tap to save name, phone & address',
                                          'పేరు, ఫోన్ & చిరునామా సేవ్ చేయండి',
                                        ),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: subtextColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.edit_rounded, size: 18, color: accentGreen),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Grouped Preferences Card
                  Container(
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: cardBorder, width: 1.4),
                      boxShadow: [
                        BoxShadow(color: shadowColor, blurRadius: 12, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.receipt_long_rounded, color: accentGreen),
                          title: Text(
                            state.t('My Orders & Receipts', 'నా ఆర్డర్లు & రసీదులు'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          subtitle: Text(
                            '${state.orders.length} ${state.t('saved orders', 'సేవ్ చేసిన ఆర్డర్లు')}',
                            style: TextStyle(fontSize: 11.5, color: subtextColor),
                          ),
                          trailing: Icon(Icons.chevron_right_rounded, color: accentGreen),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const OrdersScreen()),
                          ),
                        ),
                        Divider(height: 1, color: dividerColor),
                        SwitchListTile(
                          secondary: Icon(Icons.translate_rounded, color: accentGreen),
                          title: Text(
                            state.t('Telugu Language (తెలుగు)', 'తెలుగు భాష'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          activeThumbColor: Colors.white,
                          activeTrackColor: const Color(0xFF2E9E40),
                          value: state.isTelugu,
                          onChanged: (_) => state.toggleLanguage(),
                        ),
                        Divider(height: 1, color: dividerColor),
                        SwitchListTile(
                          secondary: Icon(Icons.dark_mode_rounded, color: accentGreen),
                          title: Text(
                            state.t('Dark Palm Theme', 'డార్క్ థీమ్'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          activeThumbColor: Colors.white,
                          activeTrackColor: const Color(0xFF2E9E40),
                          value: state.isDark,
                          onChanged: (_) => state.toggleTheme(),
                        ),
                        Divider(height: 1, color: dividerColor),
                        SwitchListTile(
                          secondary: Icon(Icons.volume_up_rounded, color: accentGreen),
                          title: Text(
                            state.t('UI Sound Effects', 'సౌండ్ ఎఫెక్ట్స్'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          activeThumbColor: Colors.white,
                          activeTrackColor: const Color(0xFF2E9E40),
                          value: state.soundEffectsEnabled,
                          onChanged: (_) => state.toggleSoundEffects(),
                        ),
                        Divider(height: 1, color: dividerColor),
                        SwitchListTile(
                          secondary: Icon(Icons.record_voice_over_rounded, color: accentGreen),
                          title: Text(
                            state.t('Buddy Voice & Greetings', 'బడ్డీ వాయిస్ & శుభాకాంక్షలు'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          activeThumbColor: Colors.white,
                          activeTrackColor: const Color(0xFF2E9E40),
                          value: state.buddyVoiceEnabled,
                          onChanged: (_) => state.toggleBuddyVoice(),
                        ),
                        Divider(height: 1, color: dividerColor),
                        SwitchListTile(
                          secondary: Icon(Icons.notifications_active_rounded, color: accentGreen),
                          title: Text(
                            state.t('5:30 AM Harvest Stock Alerts', 'ఉదయం తాజా పంట అలర్ట్స్'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          subtitle: Text(
                            state.t(
                              'Push notification when fresh stock arrives',
                              'తాజా కొబ్బరి వచ్చినప్పుడు నోటిఫికేషన్',
                            ),
                            style: TextStyle(fontSize: 11.5, color: subtextColor),
                          ),
                          activeThumbColor: Colors.white,
                          activeTrackColor: const Color(0xFF2E9E40),
                          value: state.notifyHarvest,
                          onChanged: (v) => state.setNotificationPref('harvest', v),
                        ),
                        Divider(height: 1, color: dividerColor),
                        SwitchListTile(
                          secondary: Icon(Icons.local_offer_rounded, color: accentGreen),
                          title: Text(
                            state.t('Festival & Coupon Offers', 'పండుగ & కూపన్ ఆఫర్లు'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          activeThumbColor: Colors.white,
                          activeTrackColor: const Color(0xFF2E9E40),
                          value: state.notifyOffers,
                          onChanged: (v) => state.setNotificationPref('offers', v),
                        ),
                        Divider(height: 1, color: dividerColor),
                        SwitchListTile(
                          secondary: Icon(Icons.inventory_2_rounded, color: accentGreen),
                          title: Text(
                            state.t('Order Status Updates', 'ఆర్డర్ స్టేటస్ అప్‌డేట్లు'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          activeThumbColor: Colors.white,
                          activeTrackColor: const Color(0xFF2E9E40),
                          value: state.notifyOrders,
                          onChanged: (v) => state.setNotificationPref('orders', v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Contact & Support Card
                  Container(
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: cardBorder, width: 1.4),
                      boxShadow: [
                        BoxShadow(color: shadowColor, blurRadius: 12, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.phone_rounded, color: accentGreen),
                          title: Text(
                            state.t('Call KSR Farm Desk', 'ఫోన్ చేయండి'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          subtitle: Text(
                            '${data.settings.contactPhone}\n${data.settings.contactHours}',
                            style: TextStyle(fontSize: 11.5, color: subtextColor),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Color(0xFF2E9E40),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.call_rounded, color: Colors.white, size: 17),
                          ),
                          onTap: () => ApiService.callPhone(data.settings.contactPhone),
                        ),
                        Divider(height: 1, color: dividerColor),
                        ListTile(
                          leading: Icon(Icons.location_on_rounded, color: accentGreen),
                          title: Text(
                            state.t('Orchard Address', 'తోట చిరునామా'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          subtitle: Text(
                            '${state.t(data.settings.contactAddressEn, data.settings.contactAddressTe)}\n${data.settings.contactEmail}',
                            style: TextStyle(fontSize: 11.5, color: subtextColor),
                          ),
                        ),
                        Divider(height: 1, color: dividerColor),
                        ListTile(
                          leading: const Icon(Icons.star_rate_rounded, color: Colors.amber),
                          title: Text(
                            state.t('Rate Us on Google Play', 'Google Play లో రేటింగ్ ఇవ్వండి'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          subtitle: Text(
                            state.t(
                              'Support KSR Coconuts with a 5-star review',
                              '5-స్టార్ రివ్యూతో మమ్మల్ని ప్రోత్సహించండి',
                            ),
                            style: TextStyle(fontSize: 11.5, color: subtextColor),
                          ),
                          trailing: Icon(Icons.open_in_new_rounded, size: 18, color: accentGreen),
                          onTap: () => ApiService.openExternalUrl(
                            'https://play.google.com/store/apps/details?id=com.ksrcoconuts.app',
                          ),
                        ),
                        Divider(height: 1, color: dividerColor),
                        ListTile(
                          leading: Icon(Icons.share_rounded, color: accentGreen),
                          title: Text(
                            state.t('Share KSR Coconuts App', 'యాప్‌ను షేర్ చేయండి'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          subtitle: Text(
                            state.t('Invite friends & family on WhatsApp', 'వాట్సాప్‌లో స్నేహితులకు పంపండి'),
                            style: TextStyle(fontSize: 11.5, color: subtextColor),
                          ),
                          trailing: Icon(Icons.chevron_right_rounded, color: accentGreen),
                          onTap: () => ApiService.openWhatsApp(
                            data.settings.whatsappPhone,
                            '🌴 Order fresh Ethakota coconuts, copra & cold-pressed oil directly from KSR Coconuts™!\n\nDownload on Google Play: https://play.google.com/store/apps/details?id=com.ksrcoconuts.app',
                          ),
                        ),
                        Divider(height: 1, color: dividerColor),
                        ListTile(
                          leading: Icon(Icons.info_outline_rounded, color: accentGreen),
                          title: Text(
                            state.t('App Info & Check for Updates', 'యాప్ సమాచారం & అప్‌డేట్ చెక్'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          subtitle: Text(
                            'v${AppUpdateService.installedVersion} (${AppUpdateService.installedBuildNumber}) • What\'s New & Release Notes',
                            style: TextStyle(fontSize: 11.5, color: subtextColor),
                          ),
                          trailing: Icon(Icons.chevron_right_rounded, color: accentGreen),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AppInfoScreen()),
                          ),
                        ),
                        Divider(height: 1, color: dividerColor),
                        ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              'assets/images/purlyedit_logo.png',
                              width: 28,
                              height: 28,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: Text(
                            'Designed by PurlyEdit Agency',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          subtitle: Text(
                            'Web, Mobile Apps, Video & Brand Services',
                            style: TextStyle(fontSize: 11.5, color: subtextColor),
                          ),
                          trailing: Icon(Icons.open_in_new_rounded, size: 18, color: accentGreen),
                          onTap: () => showPurlyEditPopup(
                            context,
                            whatsappPhone: data.settings.whatsappPhone,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Legal & Policies
                  const SizedBox(height: 20),
                  _sectionTitle(
                    icon: Icons.verified_user_rounded,
                    title: state.t('Legal & Policies', 'చట్టపరమైన విధానాలు'),
                    accentGreen: accentGreen,
                    headingColor: headingColor,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: cardBorder, width: 1.4),
                      boxShadow: [
                        BoxShadow(color: shadowColor, blurRadius: 12, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.verified_user_rounded, color: accentGreen),
                          title: Text(
                            state.t('Privacy Policy', 'గోప్యతా విధానం'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          trailing: Icon(Icons.chevron_right_rounded, color: accentGreen),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const LegalPoliciesScreen(initialTab: 0)),
                          ),
                        ),
                        Divider(height: 1, color: dividerColor),
                        ListTile(
                          leading: Icon(Icons.description_rounded, color: accentGreen),
                          title: Text(
                            state.t('Terms & Conditions', 'నియమ నిబంధనలు'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          trailing: Icon(Icons.chevron_right_rounded, color: accentGreen),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const LegalPoliciesScreen(initialTab: 1)),
                          ),
                        ),
                        Divider(height: 1, color: dividerColor),
                        ListTile(
                          leading: Icon(Icons.local_shipping_rounded, color: accentGreen),
                          title: Text(
                            state.t('Delivery & Refund Policy', 'డెలివరీ & రీఫండ్ విధానం'),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: headingColor),
                          ),
                          trailing: Icon(Icons.chevron_right_rounded, color: accentGreen),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const LegalPoliciesScreen(initialTab: 2)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bottom Brand Footer
                  const SizedBox(height: 22),
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: cardBorder, width: 1.5),
                            boxShadow: [BoxShadow(color: shadowColor, blurRadius: 10)],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/images/logo.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                Image.asset('assets/images/app_icon.png', fit: BoxFit.cover),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'KSR COCONUTS™',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: headingColor,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.t(
                            'Fresh Farm Coconuts from East Godavari',
                            'తూర్పు గోదావరి నుండి తాజా కొబ్బరి ఉత్పత్తులు',
                          ),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: subtextColor,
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
    );
  }

  Widget _sectionTitle({
    required IconData icon,
    required String title,
    required Color accentGreen,
    required Color headingColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 19, color: accentGreen),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: headingColor,
            ),
          ),
        ),
      ],
    );
  }

  void _showProfileDialog(BuildContext context) {
    final state = AppStateScope.of(context);
    final nameCtrl = TextEditingController(text: state.customerName);
    final phoneCtrl = TextEditingController(text: state.customerPhone);
    final addrCtrl = TextEditingController(text: state.customerAddress);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.t('Customer Profile', 'కస్టమర్ వివరాలు')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: state.t('Full Name', 'పూర్తి పేరు')),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: state.t('Phone Number', 'ఫోన్ నంబర్')),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: addrCtrl,
                maxLines: 2,
                decoration: InputDecoration(labelText: state.t('Delivery Address / Landmark', 'డెలివరీ చిరునామా')),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(state.t('Cancel', 'రద్దు')),
          ),
          ElevatedButton(
            onPressed: () {
              state.saveCustomerProfile(
                name: nameCtrl.text,
                phone: phoneCtrl.text,
                address: addrCtrl.text,
              );
              Navigator.pop(ctx);
            },
            child: Text(state.t('Save', 'సేవ్')),
          ),
        ],
      ),
    );
  }
}
