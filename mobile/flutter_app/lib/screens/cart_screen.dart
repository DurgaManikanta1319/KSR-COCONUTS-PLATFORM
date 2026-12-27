import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/site_models.dart';
import '../services/api_service.dart';
import '../services/sound_service.dart';
import '../state/app_state.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/ksr_buddy.dart';
import '../widgets/shared_widgets.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _couponCtrl = TextEditingController();
  String _selectedSlot = 'Morning (6 AM - 9 AM)';

  Future<void> _maybePromptPlayStoreReview(BuildContext context, AppState state) async {
    if (state.hasRatedApp || !context.mounted) return;
    final rate = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const KsrBuddyAvatar(
              role: KsrBuddyRole.ai,
              mood: KsrBuddyMood.love,
              size: 40,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                state.t('Enjoying KSR Coconuts?', 'KSR Coconuts నచ్చిందా?'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: Text(
          state.t(
            'Tap below to rate us 5 stars on Google Play! Your review helps our Ethakota farmers grow.',
            'Google Play లో మాకు రేటింగ్ ఇవ్వండి! మీ సమీక్ష మా రైతులకు ఎంతో సహాయపడుతుంది.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(state.t('Later', 'తర్వాత')),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.star_rounded),
            label: Text(state.t('Rate on Play Store', 'రేట్ చేయండి')),
          ),
        ],
      ),
    );
    if (rate == true) {
      await state.setHasRatedApp();
      final marketUri = Uri.parse('market://details?id=ksrcoconuts.online');
      final webUri = Uri.parse('https://play.google.com/store/apps/details?id=ksrcoconuts.online');
      if (await canLaunchUrl(marketUri)) {
        await launchUrl(marketUri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      }
    }
  }

  static const _deliverySlots = [
    ('Morning', '(6 AM - 9 AM)', 'Morning (6 AM - 9 AM)'),
    ('Afternoon', '(12 PM - 3 PM)', 'Afternoon (12 PM - 3 PM)'),
    ('Evening', '(4 PM - 7 PM)', 'Evening (4 PM - 7 PM)'),
  ];

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lang = state.language;
    final items = state.cartItems;
    final zone = state.currentZone;

    final scaffoldBg = isDark ? const Color(0xFF071A0E) : const Color(0xFFE8FAED);
    final cardBg = isDark
        ? const Color(0xFF0F2D19).withValues(alpha: 0.92)
        : Colors.white.withValues(alpha: 0.97);
    final cardBorder = isDark
        ? const Color(0xFF2E7D32).withValues(alpha: 0.55)
        : const Color(0xFF81C784);
    final headingColor = isDark ? const Color(0xFFE8FAED) : const Color(0xFF0B3B13);
    final subtextColor = isDark ? const Color(0xFFA7D7B2) : const Color(0xFF1F4D27);
    final accentGreen = isDark ? const Color(0xFF66BB6A) : const Color(0xFF156E25);
    final priceColor = isDark ? const Color(0xFFFF8A80) : const Color(0xFFC62828);
    final shadowColor = isDark
        ? const Color(0xFF00E676).withValues(alpha: 0.22)
        : const Color(0xFF00C853).withValues(alpha: 0.18);
    final heroPath = state.siteData.settings.heroImage.isNotEmpty
        ? state.siteData.settings.heroImage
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
            type: items.isEmpty ? ParticleType.leaves : ParticleType.drops,
            count: 10,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
                    child: items.isEmpty
                        ? Column(
                            children: [
                              Row(
                                children: [
                                  _circleBackButton(
                                    isDark: isDark,
                                    headingColor: headingColor,
                                    cardBg: cardBg,
                                    cardBorder: cardBorder,
                                    tooltip: state.t('Back', 'వెనుకకు'),
                                    onTap: () => state.goBackOrHome(),
                                  ),
                                  const Spacer(),
                                  _brandBadge(),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'KSR',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          color: headingColor,
                                          height: 1.0,
                                        ),
                                      ),
                                      Text(
                                        'COCONUTS™',
                                        style: TextStyle(
                                          fontSize: 8,
                                          fontWeight: FontWeight.w800,
                                          color: subtextColor,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  const SizedBox(width: 38),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                state.t('Your Harvest Bag', 'మీ ఆర్డర్ బ్యాగ్'),
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w900,
                                  color: headingColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.t('Your selected farm-fresh items', 'మీరు ఎంచుకున్న తాజా ఉత్పత్తులు'),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: subtextColor,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              _circleBackButton(
                                isDark: isDark,
                                headingColor: headingColor,
                                cardBg: cardBg,
                                cardBorder: cardBorder,
                                tooltip: state.t('Back', 'వెనుకకు'),
                                onTap: () => state.goBackOrHome(),
                              ),
                              const SizedBox(width: 10),
                              _brandBadge(),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.t('Your Harvest Bag', 'మీ ఆర్డర్ బ్యాగ్'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: headingColor,
                                      ),
                                    ),
                                    Text(
                                      state.t(
                                        'Review, adjust and place your order',
                                        'మీ ఆర్డర్‌ను సరిచూసి బుక్ చేయండి',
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
                              InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: state.clearCart,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: cardBg,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: cardBorder),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.delete_outline_rounded, size: 15, color: accentGreen),
                                      const SizedBox(width: 4),
                                      Text(
                                        state.t('Clear', 'ఖాళీ'),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: headingColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),

                  // Body
                  Expanded(
                    child: items.isEmpty
                        ? _buildEmptyState(
                            context,
                            state: state,
                            isDark: isDark,
                            cardBg: cardBg,
                            cardBorder: cardBorder,
                            headingColor: headingColor,
                            subtextColor: subtextColor,
                            accentGreen: accentGreen,
                            shadowColor: shadowColor,
                          )
                        : _buildFilledList(
                            context,
                            state: state,
                            items: items,
                            zone: zone,
                            lang: lang,
                            isDark: isDark,
                            cardBg: cardBg,
                            cardBorder: cardBorder,
                            headingColor: headingColor,
                            subtextColor: subtextColor,
                            accentGreen: accentGreen,
                            priceColor: priceColor,
                            shadowColor: shadowColor,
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

  Widget _buildEmptyState(
    BuildContext context, {
    required AppState state,
    required bool isDark,
    required Color cardBg,
    required Color cardBorder,
    required Color headingColor,
    required Color subtextColor,
    required Color accentGreen,
    required Color shadowColor,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
      child: FadeSlideIn(
        child: Column(
          children: [
            const SizedBox(height: 8),
            // Harvest Basket Hero Illustration
            KsrFloatBob(
              distance: 7,
              child: Container(
                width: 196,
                height: 196,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: isDark
                        ? [
                            const Color(0xFF1A4D2B).withValues(alpha: 0.75),
                            const Color(0xFF0A2413).withValues(alpha: 0.25),
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.95),
                            const Color(0xFFCFF3DA).withValues(alpha: 0.35),
                          ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: shadowColor,
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/images/coconut_buddy.png',
                        width: 156,
                        height: 156,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.shopping_basket_rounded,
                          size: 86,
                          color: accentGreen,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF154B1B).withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.shopping_basket_rounded, color: Color(0xFFFDE047), size: 14),
                            SizedBox(width: 5),
                            Text(
                              'KSR HARVEST',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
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
            const SizedBox(height: 18),
            Text(
              state.t('Your Bag is Empty', 'మీ బ్యాగ్ ఖాళీగా ఉంది'),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: headingColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              state.t(
                "Looks like you haven't added any items yet. Explore our fresh coconuts, oil, copra and more from the Farm Market.",
                'మీరు ఇంకా ఏమీ చేర్చలేదు. మార్కెట్ నుండి తాజా కొబ్బరి బొండాలు, నూనె, కురిడీని ఎంచుకోండి.',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: subtextColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),

            // 3 Trust Feature Cards
            Row(
              children: [
                _emptyFeatureTile(
                  icon: Icons.eco_rounded,
                  label: state.t('Farm Fresh\nProducts', 'తాజా తోట\nఉత్పత్తులు'),
                  isDark: isDark,
                  cardBg: cardBg,
                  cardBorder: cardBorder,
                  headingColor: headingColor,
                  accentGreen: accentGreen,
                  shadowColor: shadowColor,
                ),
                const SizedBox(width: 10),
                _emptyFeatureTile(
                  icon: Icons.local_shipping_rounded,
                  label: state.t('Local\nDelivery', 'లోకల్\nడెలివరీ'),
                  isDark: isDark,
                  cardBg: cardBg,
                  cardBorder: cardBorder,
                  headingColor: headingColor,
                  accentGreen: accentGreen,
                  shadowColor: shadowColor,
                ),
                const SizedBox(width: 10),
                _emptyFeatureTile(
                  icon: Icons.verified_user_rounded,
                  label: state.t('Trusted\nQuality', 'నమ్మకమైన\nనాణ్యత'),
                  isDark: isDark,
                  cardBg: cardBg,
                  cardBorder: cardBorder,
                  headingColor: headingColor,
                  accentGreen: accentGreen,
                  shadowColor: shadowColor,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Browse Market CTA
            KsrPulseGlow(
              child: PressScale(
                child: KsrShimmerSweep(
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => state.setTab(1),
                    child: Container(
                      width: 240,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1F7A2E), Color(0xFF0E4A1A)],
                        ),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF154B1B).withValues(alpha: 0.28),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.storefront_rounded, color: Color(0xFFFDE047), size: 20),
                          const SizedBox(width: 8),
                          Text(
                            state.t('Browse Market', 'మార్కెట్ చూడండి'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilledList(
    BuildContext context, {
    required AppState state,
    required List<CartItem> items,
    required DeliveryZone? zone,
    required String lang,
    required bool isDark,
    required Color cardBg,
    required Color cardBorder,
    required Color headingColor,
    required Color subtextColor,
    required Color accentGreen,
    required Color priceColor,
    required Color shadowColor,
  }) {
    final minQty = zone != null ? state.minQtyForDeliveryZone(zone.key, zone: zone) : 50;
    final perPiece = zone != null ? state.perPieceChargeForDeliveryZone(zone.key, zone: zone) : 2;
    final req = zone != null
        ? state.orderRequirementForDeliveryZone(zone.key, zone: zone)
        : 'Same-day delivery';
    final meetsMin = state.totalCartCount >= minQty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 108),
      children: [
        KsrBuddyGuideCard(
          role: KsrBuddyRole.bag,
          mood: meetsMin ? KsrBuddyMood.excited : KsrBuddyMood.thinking,
          message: meetsMin
              ? state.t(
                  'Awesome! Your bag meets the minimum order — apply a coupon & pay safely! 🛍️💚',
                  'అద్భుతం! కనీస ఆర్డర్ పూర్తయింది — కూపన్ వాడి సురక్షితంగా చెల్లించండి! 🛍️💚',
                )
              : state.t(
                  'Tip: Select your delivery zone below (Min $minQty pcs) to unlock checkout! 🛍️🥥',
                  'సూచన: చెక్అవుట్ కోసం క్రింద మీ డెలివరీ ప్రాంతం (కనీసం $minQty పీసులు) చూడండి! 🛍️🥥',
                ),
        ),
        const SizedBox(height: 10),
        // Cart Item Cards
        ...items.map((item) {
          final isFav = state.isFavorite(item.product.slug);
          return Dismissible(
            key: ValueKey(item.product.slug),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => state.updateQty(item.product.slug, 0),
            background: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.only(right: 20),
              alignment: Alignment.centerRight,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.delete_outline_rounded, color: Colors.red),
            ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cardBorder, width: 1.4),
                boxShadow: [
                  BoxShadow(
                    color: shadowColor,
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  KsrImage(
                    path: item.product.image,
                    width: 68,
                    height: 68,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.product.title.of(lang),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14.5,
                            color: headingColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.product.price,
                          style: TextStyle(
                            color: priceColor,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: !meetsMin
                                ? (isDark ? const Color(0xFF3E2723) : const Color(0xFFFFF3E0))
                                : (isDark ? const Color(0xFF143820) : const Color(0xFFE8F5E9)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            !meetsMin
                                ? state.t('Min Booking: $minQty pcs', 'కనీస బుకింగ్: $minQty పీసులు')
                                : '₹${item.lineTotal.toStringAsFixed(0)} (${item.quantity} pcs)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: !meetsMin
                                  ? (isDark ? const Color(0xFFFFCC80) : const Color(0xFFBF360C))
                                  : accentGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () => state.updateQty(item.product.slug, item.quantity - 1),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF143820) : const Color(0xFFE8F5E9),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.remove_rounded, size: 17, color: headingColor),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '${item.quantity}',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            color: headingColor,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => state.updateQty(item.product.slug, item.quantity + 1),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: Color(0xFF1B7A2B),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add_rounded, size: 17, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => state.toggleFavorite(item.product.slug),
                        borderRadius: BorderRadius.circular(999),
                        child: Icon(
                          isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 19,
                          color: isFav ? Colors.redAccent : subtextColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),

        // Delivery Zone & Preferred Slot Card
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cardBorder, width: 1.4),
            boxShadow: [
              BoxShadow(color: shadowColor, blurRadius: 12, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const KsrBuddySvg(KsrBuddyIcon.location, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    state.t('Delivery Zone', 'డెలివరీ ప్రాంతం'),
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5, color: headingColor),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: state.selectedZoneKey,
                isExpanded: true,
                dropdownColor: isDark ? const Color(0xFF0F2D19) : Colors.white,
                style: TextStyle(
                  color: headingColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: isDark ? const Color(0xFF0A2112) : const Color(0xFFF6FBF6),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: isDark
                          ? const Color(0xFF2E7D32).withValues(alpha: 0.45)
                          : const Color(0xFFD0E8D0),
                    ),
                  ),
                ),
                items: state.siteData.deliveryZones.where((z) => z.showInApp).map((z) {
                  final adv = z.key != 'local' && !z.timeRange.toLowerCase().contains('1 day')
                      ? ' • Order 1 day before'
                      : '';
                  return DropdownMenuItem(
                    value: z.key,
                    child: Text(
                      '${z.name.of(lang)} (${z.timeRange}$adv)',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (v) {
                  if (v != null) {
                    SoundService.truckDelivery();
                    state.selectZone(v);
                  }
                },
              ),
              if (zone != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: !meetsMin
                        ? (isDark ? const Color(0xFF332419) : const Color(0xFFFCF3DF))
                        : (isDark ? const Color(0xFF143820) : const Color(0xFFE8F5E9)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.local_shipping_rounded,
                        size: 18,
                        color: !meetsMin
                            ? (isDark ? const Color(0xFFFFCC80) : const Color(0xFF2E7D32))
                            : accentGreen,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          !meetsMin
                              ? state.t(
                                  'Min $minQty pcs required for ${zone.name.en} (₹$perPiece/pc, no free delivery) • $req',
                                  '${zone.name.te} కు కనీసం $minQty పీసులు అవసరం (పీస్‌కు ₹$perPiece) • $req',
                                )
                              : state.t(
                                  'Delivery: ₹${state.totalCartCount * perPiece} (₹$perPiece/pc, no free delivery) • $req',
                                  'డెలివరీ: ₹${state.totalCartCount * perPiece} (పీస్‌కు ₹$perPiece) • $req',
                                ),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: headingColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const KsrBuddySvg(KsrBuddyIcon.calendar, size: 19),
                  const SizedBox(width: 6),
                  Text(
                    state.t('Preferred Delivery Slot', 'డెలివరీ సమయం'),
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: headingColor),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: _deliverySlots.map((slot) {
                  final (title, time, fullVal) = slot;
                  final active = _selectedSlot == fullVal;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: fullVal == _deliverySlots.last.$3 ? 0 : 7),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => setState(() => _selectedSlot = fullVal),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
                          decoration: BoxDecoration(
                            gradient: active
                                ? const LinearGradient(
                                    colors: [Color(0xFF2E8B3D), Color(0xFF155E22)],
                                  )
                                : null,
                            color: active
                                ? null
                                : (isDark ? const Color(0xFF0A2112) : const Color(0xFFF6FBF6)),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: active
                                  ? const Color(0xFF81C784)
                                  : (isDark
                                      ? const Color(0xFF2E7D32).withValues(alpha: 0.4)
                                      : const Color(0xFFD0E8D0)),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: active ? Colors.white : headingColor,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                time,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.8,
                                  fontWeight: FontWeight.w600,
                                  color: active ? Colors.white.withValues(alpha: 0.9) : subtextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Promo / Festival Coupon Card
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cardBorder, width: 1.4),
            boxShadow: [
              BoxShadow(color: shadowColor, blurRadius: 12, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.local_offer_rounded, size: 17, color: accentGreen),
                  const SizedBox(width: 6),
                  Text(
                    state.t('Promo / Festival Coupon', 'ప్రోమో / పండుగ కూపన్'),
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: headingColor),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (state.appliedCoupon.isNotEmpty)
                Chip(
                  backgroundColor: isDark ? const Color(0xFF1B4D2B) : const Color(0xFFD9F2B4),
                  label: Text(
                    '${state.appliedCoupon} (-₹${state.couponDiscount.toStringAsFixed(0)})',
                    style: TextStyle(
                      color: isDark ? const Color(0xFFC8F7C5) : const Color(0xFF0E4A24),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  deleteIcon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: isDark ? const Color(0xFFC8F7C5) : const Color(0xFF0E4A24),
                  ),
                  onDeleted: state.removeCoupon,
                )
              else ...[
                if (state.activeCoupons.isNotEmpty) ...[
                  SizedBox(
                    height: 52,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.activeCoupons.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (ctx, i) {
                        final coupon = state.activeCoupons[i];
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            final err = state.applyCoupon(coupon.code);
                            if (err != null && context.mounted) {
                              SoundService.error();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(err)),
                              );
                            } else {
                              SoundService.celebration();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF143820) : const Color(0xFFE5F6E4),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF2E7D32).withValues(alpha: 0.5)
                                    : const Color(0xFFB7E4B6),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.local_offer_rounded, size: 15, color: accentGreen),
                                const SizedBox(width: 6),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      coupon.code,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 11.5,
                                        color: headingColor,
                                      ),
                                    ),
                                    Text(
                                      coupon.badgeLabel,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 10.5,
                                        color: subtextColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _couponCtrl,
                        textCapitalization: TextCapitalization.characters,
                        style: TextStyle(color: headingColor, fontWeight: FontWeight.w700, fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'GODAVARI10 / WEDDING5',
                          hintStyle: TextStyle(color: subtextColor.withValues(alpha: 0.7), fontSize: 12.5),
                          prefixIcon: Icon(Icons.local_offer_outlined, size: 17, color: accentGreen),
                          isDense: true,
                          filled: true,
                          fillColor: isDark ? const Color(0xFF0A2112) : const Color(0xFFF6FBF6),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: cardBorder),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        final err = state.applyCoupon(_couponCtrl.text);
                        if (err != null) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                        } else {
                          _couponCtrl.clear();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2E8B3D), Color(0xFF155E22)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          state.t('Apply', 'అప్లై'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Bill Summary Card
        Container(
          padding: const EdgeInsets.all(16),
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
              if (!meetsMin) ...[
                _billRow(
                  state.t('1 Piece Price', '1 పీస్ ధర'),
                  '₹${items.first.product.numericPrice.toStringAsFixed(0)} / piece',
                  headingColor: headingColor,
                  subtextColor: subtextColor,
                ),
                const SizedBox(height: 8),
                _billRow(
                  state.t('Minimum Booking (${zone?.name.en ?? 'Local'})', 'కనీస బుకింగ్'),
                  '$minQty pieces (Current: ${state.totalCartCount})',
                  headingColor: headingColor,
                  subtextColor: subtextColor,
                ),
                const SizedBox(height: 8),
                _billRow(
                  state.t('Delivery Charge', 'డెలివరీ ఛార్జ్'),
                  '₹$perPiece / piece',
                  headingColor: headingColor,
                  subtextColor: subtextColor,
                ),
                const SizedBox(height: 8),
                _billRow(
                  state.t('Order Requirement', 'ఆర్డర్ నియమం'),
                  req,
                  headingColor: headingColor,
                  subtextColor: subtextColor,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final needed = minQty - state.totalCartCount;
                      state.updateQty(
                        items.first.product.slug,
                        items.first.quantity + needed,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: accentGreen,
                      side: BorderSide(color: accentGreen),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                    label: Text(
                      state.t(
                        'Book Minimum $minQty Pieces',
                        'కనీసం $minQty పీసులు బుక్ చేయండి',
                      ),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ] else ...[
                _billRow(
                  state.t(
                    'Subtotal (${state.totalCartCount} pieces)',
                    'మొత్తం ధర (${state.totalCartCount} పీసులు)',
                  ),
                  '₹${state.cartSubtotal.toStringAsFixed(0)}',
                  headingColor: headingColor,
                  subtextColor: subtextColor,
                ),
                const SizedBox(height: 8),
                _billRow(
                  state.t('Minimum Order (${zone?.name.en ?? 'Local'})', 'కనీస ఆర్డర్'),
                  '$minQty pcs ✓',
                  headingColor: headingColor,
                  subtextColor: subtextColor,
                ),
                if (state.couponDiscount > 0) ...[
                  const SizedBox(height: 8),
                  _billRow(
                    '${state.t('Coupon', 'కూపన్')} (${state.appliedCoupon})',
                    '-₹${state.couponDiscount.toStringAsFixed(0)}',
                    headingColor: accentGreen,
                    subtextColor: subtextColor,
                  ),
                ],
                const SizedBox(height: 8),
                _billRow(
                  state.t(
                    'Delivery Charge (₹$perPiece/pc × ${state.totalCartCount} pcs)',
                    'డెలివరీ ఛార్జ్ (₹$perPiece × ${state.totalCartCount})',
                  ),
                  '₹${state.deliveryFee}',
                  headingColor: headingColor,
                  subtextColor: subtextColor,
                ),
                const SizedBox(height: 8),
                _billRow(
                  state.t('Order Requirement', 'ఆర్డర్ నియమం'),
                  req,
                  headingColor: headingColor,
                  subtextColor: subtextColor,
                ),
                Divider(height: 22, color: cardBorder),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      state.t('Total Payable', 'చెల్లించాల్సిన మొత్తం'),
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        color: headingColor,
                      ),
                    ),
                    AnimatedRupeeText(
                      amount: state.grandTotal,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 19,
                        color: accentGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (state.coinsBalance > 0) ...[
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cardBorder),
            ),
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              secondary: const KsrBuddySvg(KsrBuddyIcon.coconut, size: 24),
              title: Text(
                state.t(
                  'Use Buddy Coins (🪙 ${state.coinsBalance} available)',
                  'బడ్డీ నాణేలు వాడండి (🪙 ${state.coinsBalance} ఉన్నాయి)',
                ),
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: headingColor),
              ),
              subtitle: Text(
                state.t('1 Coin = ₹1 instant discount', '1 నాణెం = ₹1 తగ్గింపు'),
                style: TextStyle(fontSize: 11.5, color: subtextColor),
              ),
              value: state.useCoinsAtCheckout,
              onChanged: state.setUseCoinsAtCheckout,
            ),
          ),
        ],
        const SizedBox(height: 14),

        // Primary Checkout Button
        PressScale(
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () {
              if (!meetsMin) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      state.t(
                        'Minimum order for ${zone?.name.en ?? 'this zone'} is $minQty pieces. Please add ${minQty - state.totalCartCount} more pieces.',
                        '${zone?.name.te ?? 'ఈ ప్రాంతం'} కు కనీస ఆర్డర్ $minQty పీసులు. దయచేసి ఇంకా ${minQty - state.totalCartCount} పీసులు చేర్చండి.',
                      ),
                    ),
                  ),
                );
                return;
              }
              final coinsDiscount = state.useCoinsAtCheckout
                  ? math.min(state.coinsBalance.toDouble(), math.max(0.0, state.grandTotal - 1))
                  : 0.0;
              final payableAmount = (state.grandTotal - coinsDiscount).clamp(1.0, double.infinity);
              final summary = items.map((i) => '${i.product.title.en} x${i.quantity}').join(', ');
              showUpiCheckoutSheet(
                context,
                amount: payableAmount,
                summaryLabel: '$summary ($_selectedSlot)',
                primarySlug: items.first.product.slug,
                totalQty: state.totalCartCount,
                onSuccessClear: () {
                  if (coinsDiscount > 0) {
                    unawaited(state.redeemUsedCoins(coinsDiscount.round()));
                  }
                  unawaited(state.earnCoinsForOrder(payableAmount));
                  state.clearCart();
                  if (context.mounted) {
                    unawaited(_maybePromptPlayStoreReview(context, state));
                  }
                },
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1F7A2E), Color(0xFF0E4A1A)],
                ),
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF154B1B).withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_cart_checkout_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '${state.t('Pay via UPI', 'UPI ద్వారా చెల్లించండి')} • ₹${(state.useCoinsAtCheckout ? (state.grandTotal - math.min(state.coinsBalance.toDouble(), math.max(0.0, state.grandTotal - 1))).clamp(1.0, double.infinity) : state.grandTotal).toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // WhatsApp Order Button
        PressScale(
          child: OutlinedButton.icon(
            onPressed: () async {
              if (!meetsMin) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      state.t(
                        'Minimum order for ${zone?.name.en ?? 'this zone'} is $minQty pieces. Please add ${minQty - state.totalCartCount} more pieces.',
                        '${zone?.name.te ?? 'ఈ ప్రాంతం'} కు కనీస ఆర్డర్ $minQty పీసులు. దయచేసి ఇంకా ${minQty - state.totalCartCount} పీసులు చేర్చండి.',
                      ),
                    ),
                  ),
                );
                return;
              }
              final orderRef = 'KSR${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
              await state.addOrder(
                OrderRecord(
                  orderRef: orderRef,
                  createdAt: DateTime.now(),
                  items: items
                      .map(
                        (i) => OrderItemEntry(
                          slug: i.product.slug,
                          title: i.product.title.en,
                          quantity: i.quantity,
                          unitPrice: i.product.numericPrice,
                        ),
                      )
                      .toList(),
                  zoneName: zone?.name.en ?? 'Local',
                  deliveryFee: state.deliveryFee,
                  totalAmount: state.grandTotal,
                  paymentMethod: 'WhatsApp',
                  customerName: state.customerName,
                  customerPhone: state.customerPhone,
                ),
              );
              final lines = items
                  .map((i) => '• ${i.product.title.en} x${i.quantity} = ₹${i.lineTotal.toStringAsFixed(0)}')
                  .join('\n');
              final customerInfo = [
                if (state.customerName.isNotEmpty) '• *Customer:* ${state.customerName}',
                if (state.customerPhone.isNotEmpty) '• *Phone:* ${state.customerPhone}',
                if (state.customerAddress.isNotEmpty) '• *Address:* ${state.customerAddress}',
              ].join('\n');
              final advanceNote = (zone != null && zone.key != 'local')
                  ? '• *Advance Notice:* Ordered 1 day before delivery\n'
                  : '';
              final msg =
                  '${state.siteData.settings.whatsappGreeting}\n'
                  '🛒 *NEW APP ORDER ($orderRef)*\n\n$lines\n\n'
                  '${customerInfo.isNotEmpty ? '$customerInfo\n' : ''}'
                  '• *Zone:* ${zone?.name.en ?? 'Local'}\n'
                  '• *Slot:* $_selectedSlot\n'
                  '$advanceNote'
                  '• *Delivery:* ${state.deliveryFee == 0 ? 'FREE' : '₹${state.deliveryFee}'}\n'
                  '• *Total:* ₹${state.grandTotal.toStringAsFixed(0)}\n\n'
                  'Please confirm my order.';
              await ApiService.openWhatsApp(state.siteData.settings.whatsappPhone, msg);
              if (context.mounted) {
                await showOrderCelebration(
                  context,
                  title: state.t('Order Confirmed!', 'ఆర్డర్ నిర్ధారించబడింది!'),
                  subtitle: state.t(
                    'Ref $orderRef saved to My Orders & Receipts.',
                    'Ref $orderRef మీ ఆర్డర్లలో సేవ్ చేయబడింది.',
                  ),
                );
              }
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: cardBg,
              foregroundColor: headingColor,
              side: BorderSide(color: cardBorder, width: 1.4),
              padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
            ),
            icon: Icon(Icons.chat_rounded, color: accentGreen),
            label: Text(
              state.t(
                'Order via WhatsApp (Cash / UPI on Delivery)',
                'వాట్సాప్‌లో ఆర్డర్ చేయండి',
              ),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }

  Widget _circleBackButton({
    required bool isDark,
    required Color headingColor,
    required Color cardBg,
    required Color cardBorder,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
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
    );
  }

  Widget _brandBadge() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white, width: 1.4),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/logo.jpg',
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Image.asset('assets/images/app_icon.png', fit: BoxFit.cover),
      ),
    );
  }

  Widget _emptyFeatureTile({
    required IconData icon,
    required String label,
    required bool isDark,
    required Color cardBg,
    required Color cardBorder,
    required Color headingColor,
    required Color accentGreen,
    required Color shadowColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cardBorder, width: 1.4),
          boxShadow: [
            BoxShadow(color: shadowColor, blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF143820) : const Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: accentGreen, size: 19),
                ),
                const SizedBox(width: 4),
                ClipOval(
                  child: Image.asset(
                    'assets/images/coconut_buddy.png',
                    width: 18,
                    height: 18,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                height: 1.2,
                color: headingColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _billRow(
    String label,
    String value, {
    required Color headingColor,
    required Color subtextColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: subtextColor,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
            color: headingColor,

          ),
        ),
      ],
    );
  }
}
