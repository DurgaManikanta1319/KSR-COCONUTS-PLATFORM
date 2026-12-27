import 'package:flutter/material.dart';
import '../models/site_models.dart';
import '../services/api_service.dart';
import '../services/app_update_service.dart';
import '../services/sound_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/festival_banner_popup.dart';
import '../widgets/purly_edit_popup.dart';
import '../widgets/shared_widgets.dart';
import 'admin_screen.dart';
import 'ai_buddy_screen.dart';
import 'help_center_screen.dart';
import 'orders_screen.dart';
import 'settings_screen.dart';
import 'subscription_screen.dart';
import '../widgets/ksr_buddy.dart';

class HomeScreen extends StatelessWidget {
  final void Function(String category) onSelectCategory;

  const HomeScreen({super.key, required this.onSelectCategory});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final lang = state.language;
    final data = state.siteData;
    if (AppUpdateService.hasUpdateAvailable(data.settings.appUpdate)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          AppUpdateService.showUpdatePopupIfNeeded(
            context,
            data.settings.appUpdate,
            isTelugu: lang == 'te',
          );
        }
      });
    }
    final featured = data.products.take(5).toList();
    final seasonal = data.settings.resolveSeasonalTheme(DateTime.now());
    final particleType = switch (seasonal) {
      SeasonalTheme.winter => ParticleType.snow,
      SeasonalTheme.christmas => ParticleType.snow,
      SeasonalTheme.newYear => ParticleType.sparkles,
      SeasonalTheme.pongal => ParticleType.confetti,
      SeasonalTheme.standard => ParticleType.leaves,
    };

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark ? const Color(0xFF071A0E) : const Color(0xFFE8FAED);
    final appBarBg = isDark
        ? const Color(0xFF091F11).withValues(alpha: 0.90)
        : const Color(0xFFECFAEF).withValues(alpha: 0.90);
    final cardBg = isDark
        ? const Color(0xFF0F2D19).withValues(alpha: 0.92)
        : Colors.white.withValues(alpha: 0.97);
    final cardBorder = isDark
        ? const Color(0xFF2E7D32).withValues(alpha: 0.55)
        : const Color(0xFF81C784);
    final pillBg = isDark ? const Color(0xFF143820) : const Color(0xFFE8F5E9);
    final headingColor = isDark ? const Color(0xFFE8FAED) : const Color(0xFF0B3B13);
    final subtextColor = isDark ? const Color(0xFFA7D7B2) : const Color(0xFF1F4D27);
    final accentGreen = isDark ? const Color(0xFF66BB6A) : const Color(0xFF156E25);
    final priceColor = isDark ? const Color(0xFFFF8A80) : const Color(0xFFC62828);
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
          Positioned(
            top: -80,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      (isDark ? const Color(0xFF2E9E40) : const Color(0xFF81C784))
                          .withValues(alpha: isDark ? 0.16 : 0.24),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Particles(
            type: particleType,
            count: 14,
            child: RefreshIndicator(
              onRefresh: state.refreshSiteData,
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    pinned: true,
                    toolbarHeight: 74,
                    backgroundColor: Colors.transparent,
                    surfaceTintColor: Colors.transparent,
                    elevation: 0,
                    titleSpacing: 10,
                    automaticallyImplyLeading: false,
                    title: Container(
                      height: 58,
                      padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF0A472D).withValues(alpha: 0.96)
                            : const Color(0xFFE6F7EA).withValues(alpha: 0.96),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: const Color(0xFF35C978),
                          width: 1.7,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF35C978).withValues(alpha: 0.38),
                            blurRadius: 12,
                            offset: const Offset(0, 3),
                          ),
                          BoxShadow(
                            color: (isDark
                                    ? const Color(0xFFDFFF00)
                                    : const Color(0xFFE8FF70))
                                .withValues(alpha: 0.20),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF35C978), width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: shadowColor,
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/images/logo.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Image.asset('assets/images/app_icon.png', fit: BoxFit.cover),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'KSR Coconuts',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.titleLarge?.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: headingColor,
                                ),
                              ),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_rounded,
                                    size: 11,
                                    color: isDark ? const Color(0xFFFF8A80) : const Color(0xFFD32F2F),
                                  ),
                                  const SizedBox(width: 2),
                                  Expanded(
                                    child: Text(
                                      state.t('Ethakota, AP', 'ఈతకోట, తూ.గో'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: subtextColor,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      IconButton(
                        tooltip: state.t('Notifications', 'నోటిఫికేషన్లు'),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                        onPressed: () {
                          SoundService.notification();
                          _showNotificationsSheet(context);
                        },
                        icon: KsrPulseGlow(
                          maxScale: state.unreadNotificationCount > 0 ? 1.08 : 1.0,
                          child: Badge(
                            isLabelVisible: state.unreadNotificationCount > 0,
                            label: Text('${state.unreadNotificationCount}'),
                            backgroundColor: const Color(0xFFD32F2F),
                            child: const KsrBuddySvg(KsrBuddyIcon.notification, size: 22),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: state.t('My Orders', 'నా ఆర్డర్లు'),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const OrdersScreen()),
                        ),
                        icon: Badge(
                          isLabelVisible: state.orders.isNotEmpty,
                          label: Text('${state.orders.length}'),
                          child: const KsrBuddySvg(KsrBuddyIcon.receipt, size: 21),
                        ),
                      ),
                      IconButton(
                        tooltip: state.t('Buddy Settings', 'బడ్డీ సెట్టింగ్స్'),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SettingsScreen()),
                        ),
                        icon: const KsrBuddySvg(KsrBuddyIcon.settings, size: 22),
                      ),
                      PopupMenuButton<String>(
                        tooltip: state.t('Language', 'భాష', 'भाषा'),
                        onSelected: state.setLanguage,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        itemBuilder: (ctx) => [
                          PopupMenuItem(
                            value: 'en',
                            child: Row(
                              children: [
                                if (state.language == 'en')
                                  const Icon(Icons.check_rounded, size: 16, color: Color(0xFF35C978))
                                else
                                  const SizedBox(width: 16),
                                const SizedBox(width: 8),
                                const Text('English (EN)', style: TextStyle(fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'te',
                            child: Row(
                              children: [
                                if (state.language == 'te')
                                  const Icon(Icons.check_rounded, size: 16, color: Color(0xFF35C978))
                                else
                                  const SizedBox(width: 16),
                                const SizedBox(width: 8),
                                const Text('తెలుగు (Telugu)', style: TextStyle(fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'hi',
                            child: Row(
                              children: [
                                if (state.language == 'hi')
                                  const Icon(Icons.check_rounded, size: 16, color: Color(0xFF35C978))
                                else
                                  const SizedBox(width: 16),
                                const SizedBox(width: 8),
                                const Text('हिंदी (Hindi)', style: TextStyle(fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: cardBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state.languageLabel,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: headingColor,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(Icons.keyboard_arrow_down_rounded, size: 14, color: headingColor),
                            ],
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: state.t('Menu', 'మెనూ'),
                        padding: EdgeInsets.zero,
                        icon: Icon(Icons.more_vert_rounded, size: 20, color: headingColor),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        onSelected: (value) {
                          if (value == 'settings') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SettingsScreen()),
                            );
                          } else if (value == 'help') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const HelpCenterScreen()),
                            );
                          } else if (value == 'admin') {
                            Navigator.of(context).push(
                              PageRouteBuilder(
                                transitionDuration: const Duration(milliseconds: 380),
                                reverseTransitionDuration: const Duration(milliseconds: 280),
                                pageBuilder: (_, _, _) => const AdminScreen(),
                                transitionsBuilder: (_, anim, _, child) {
                                  final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
                                  return FadeTransition(
                                    opacity: curved,
                                    child: ScaleTransition(
                                      scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
                                      child: child,
                                    ),
                                  );
                                },
                              ),
                            );
                          } else if (value == 'theme') {
                            state.toggleTheme();
                          } else if (value == 'logout') {
                            _showSignOutSheet(context, state);
                          }
                        },
                        itemBuilder: (ctx) => [
                          PopupMenuItem<String>(
                            value: 'settings',
                            child: Row(
                              children: [
                                const KsrBuddySvg(KsrBuddyIcon.settings, size: 19),
                                const SizedBox(width: 10),
                                Text(state.t('Buddy Settings', 'బడ్డీ సెట్టింగ్స్')),
                              ],
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'help',
                            child: Row(
                              children: [
                                const KsrBuddySvg(KsrBuddyIcon.chat, size: 19),
                                const SizedBox(width: 10),
                                Text(state.t('Help Center', 'సహాయ కేంద్రం')),
                              ],
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'admin',
                            child: Row(
                              children: [
                                Icon(Icons.admin_panel_settings_rounded, size: 19, color: cs.primary),
                                const SizedBox(width: 10),
                                Text(state.t('Admin Panel', 'అడ్మిన్ ప్యానెల్')),
                              ],
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'theme',
                            child: Row(
                              children: [
                                Icon(
                                  state.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                                  size: 19,
                                  color: cs.primary,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  state.isDark
                                      ? state.t('Light Theme', 'లైట్ థీమ్')
                                      : state.t('Dark Theme', 'డార్క్ థీమ్'),
                                ),
                              ],
                            ),
                          ),
                          if (state.isLoggedIn)
                            PopupMenuItem<String>(
                              value: 'logout',
                              child: Row(
                                children: [
                                  Icon(Icons.logout_rounded, size: 19, color: cs.secondary),
                                  const SizedBox(width: 10),
                                  Text(state.t('Sign Out', 'లాగ్ అవుట్')),
                                ],
                              ),
                            ),
                        ],
                      ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        if (data.settings.appUpdate.enabled)
                          _AppUpdateBannerCard(
                            config: data.settings.appUpdate,
                            isTelugu: state.isTelugu,
                          ),

                        // Cute Coconut Buddy + Ask AI Buddy Hero
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 30),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                            child: Row(
                              children: [
                                KsrFloatBob(
                                  distance: 5,
                                  child: Container(
                                    width: 124,
                                    height: 124,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF1B5E20).withValues(alpha: 0.14),
                                          blurRadius: 18,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Image.asset(
                                      'assets/images/coconut_buddy.png',
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Image.asset('assets/images/logo.jpg', fit: BoxFit.cover),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        state.t('Hi there! 👋', 'నమస్కారం! 👋'),
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          color: headingColor,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        state.t('How can I help you today?', 'ఈ రోజు నేను మీకు ఎలా సహాయపడగలను?'),
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: subtextColor,
                                          height: 1.25,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      PressScale(
                                        child: KsrShimmerSweep(
                                          borderRadius: BorderRadius.circular(999),
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(999),
                                            onTap: () {
                                              SoundService.buddyVoiceCue();
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(builder: (_) => const AiBuddyScreen()),
                                              );
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                                              decoration: BoxDecoration(
                                                gradient: const LinearGradient(
                                                  colors: [Color(0xFF2E8B3D), Color(0xFF155E22)],
                                                ),
                                                borderRadius: BorderRadius.circular(999),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: const Color(0xFF155E22).withValues(alpha: 0.28),
                                                    blurRadius: 10,
                                                    offset: const Offset(0, 4),
                                                  ),
                                                ],
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFDE047), size: 15),
                                                  const SizedBox(width: 6),
                                                  Flexible(
                                                    child: Text(
                                                      state.t('Ask AI Buddy', 'AI బడ్డీని అడగండి'),
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 12.5,
                                                        fontWeight: FontWeight.w800,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 15),
                                                ],
                                              ),
                                            ),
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
                        const SizedBox(height: 10),

                        // Live Database Sync & Festive Seasonal Wishes Strip
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 45),
                          child: Row(
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: state.isLoading ? null : state.refreshSiteData,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: cardBg,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: cardBorder, width: 1.4),
                                    boxShadow: [
                                      BoxShadow(color: shadowColor, blurRadius: 8, offset: const Offset(0, 2)),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: state.isLoading
                                              ? Colors.amber
                                              : ((state.api.lastSyncVersion ?? 0) > 0
                                                  ? const Color(0xFF00E676)
                                                  : Colors.orangeAccent),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        state.isLoading
                                            ? state.t('Syncing...', 'సింక్...')
                                            : ((state.api.lastSyncVersion ?? 0) > 0
                                                ? state.t('Live Sync', 'లైవ్ డేటా')
                                                : state.t('Cached', 'క్యాష్')),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          color: headingColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: cardBg,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: cardBorder, width: 1.4),
                                    boxShadow: [
                                      BoxShadow(color: shadowColor, blurRadius: 8, offset: const Offset(0, 2)),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        switch (seasonal) {
                                          SeasonalTheme.winter => Icons.ac_unit_rounded,
                                          SeasonalTheme.christmas => Icons.park_rounded,
                                          SeasonalTheme.newYear => Icons.celebration_rounded,
                                          SeasonalTheme.pongal => Icons.wb_sunny_rounded,
                                          SeasonalTheme.standard => Icons.eco_rounded,
                                        },
                                        size: 14,
                                        color: accentGreen,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          switch (seasonal) {
                                            SeasonalTheme.winter => state.t(
                                                'Winter Harvest • Fresh & Pure',
                                                'శీతాకాలపు తాజా కొబ్బరి పంట',
                                              ),
                                            SeasonalTheme.christmas => state.t(
                                                'Merry Christmas Wishes! 🎄',
                                                'క్రిస్మస్ శుభాకాంక్షలు! 🎄',
                                              ),
                                            SeasonalTheme.newYear => state.t(
                                                'Happy New Year Wishes! 🎆',
                                                'నూతన సంవత్సర శుభాకాంక్షలు! 🎆',
                                              ),
                                            SeasonalTheme.pongal => state.t(
                                                'Happy Sankranti / Pongal! 🌾',
                                                'సంక్రాంతి శుభాకాంక్షలు! 🌾',
                                              ),
                                            SeasonalTheme.standard => state.t(
                                                'Fresh Ethakota Farm Harvest 🌴',
                                                'ఈతకోట తాజా కొబ్బరి పంట 🌴',
                                              ),
                                          },
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: headingColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // 2x2 Frosted White Quick Action Grid
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 60),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _DashboardTileCard(
                                      icon: Icons.shopping_cart_rounded,
                                      title: state.t('Shop Market', 'మార్కెట్'),
                                      subtitle: state.t('Fresh Coconuts & More', 'తాజా కొబ్బరి & మరిన్ని'),
                                      onTap: () => state.setTab(1),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _DashboardTileCard(
                                      icon: Icons.layers_rounded,
                                      title: state.t('Bulk Orders', 'బల్క్ ఆర్డర్లు'),
                                      subtitle: state.t('Events & Business', 'ఈవెంట్లు & వ్యాపారం'),
                                      onTap: () => state.setTab(3),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: _DashboardTileCard(
                                      icon: Icons.eco_rounded,
                                      title: state.t('Farm Info', 'తోట వివరాలు'),
                                      subtitle: state.t('Our Orchards & Process', 'మా తోటలు & విధానం'),
                                      onTap: () => state.setTab(4),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _DashboardTileCard(
                                      icon: Icons.groups_rounded,
                                      title: state.t('Team', 'మా బృందం'),
                                      subtitle: state.t('Meet Our Team', 'మా బృందాన్ని కలవండి'),
                                      onTap: () => state.setTab(5),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Wide Farm Banner Card ("From Our Farm To Your Family")
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 90),
                          child: BouncyTap(
                            onTap: () => _showFarmStoryDialog(context, state),
                            child: Container(
                              height: 120,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(color: cardBorder, width: 1.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: shadowColor,
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  KsrImage(
                                    path: heroPath,
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: isDark
                                            ? [
                                                const Color(0xFF071A0E).withValues(alpha: 0.78),
                                                const Color(0xFF071A0E).withValues(alpha: 0.35),
                                              ]
                                            : [
                                                Colors.white.withValues(alpha: 0.74),
                                                Colors.white.withValues(alpha: 0.30),
                                              ],
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 54),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            state.t('From Our Farm\nTo Your Family', 'మా తోట నుండి\nమీ కుటుంబానికి'),
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: headingColor,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w900,
                                              height: 1.15,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Container(
                                            width: 90,
                                            height: 3,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF2E8B3D),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 14,
                                    bottom: 14,
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.94),
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.16),
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow_rounded,
                                        color: Color(0xFF154B1B),
                                        size: 26,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Today's Harvest Rates + Share Rates Pill + 2-Col Product Rate Cards
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 110),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.bar_chart_rounded, color: accentGreen, size: 20),
                                      const SizedBox(width: 6),
                                      Text(
                                        state.t("Today's Harvest Rates", 'నేటి కొబ్బరి ధరలు'),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                          color: headingColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(999),
                                    onTap: () {
                                      final lines = data.products
                                          .map((p) => '• ${p.title.en}: *${p.price}*')
                                          .join('\n');
                                      final msg =
                                          '🌴 *KSR COCONUTS™ — TODAY\'S RATE CARD*\n'
                                          '📍 Ethakota, East Godavari\n\n$lines\n\n'
                                          'Direct Farm-to-Door Delivery!';
                                      ApiService.openWhatsApp(data.settings.whatsappPhone, msg);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: cardBg,
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(color: cardBorder),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const KsrBuddySvg(KsrBuddyIcon.share, size: 16),
                                          const SizedBox(width: 5),
                                          Text(
                                            state.t('Share Rates', 'ధరలు షేర్'),
                                            style: TextStyle(
                                              fontSize: 11.5,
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
                              const SizedBox(height: 10),
                              if (data.products.length >= 2)
                                Row(
                                  children: [
                                    Expanded(
                                      child: _RateHighlightCard(
                                        product: data.products[0],
                                        lang: lang,
                                        onTap: () => showProductDetailSheet(context, data.products[0]),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _RateHighlightCard(
                                        product: data.products[1],
                                        lang: lang,
                                        onTap: () => showProductDetailSheet(context, data.products[1]),
                                      ),
                                    ),
                                  ],
                                ),
                              if (data.products.length > 2) ...[
                                const SizedBox(height: 10),
                                SizedBox(
                                  height: 36,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: data.products.length - 2,
                                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                                    itemBuilder: (ctx, i) {
                                      final p = data.products[i + 2];
                                      return BouncyTap(
                                        onTap: () => showProductDetailSheet(context, p),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: cardBg,
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(color: cardBorder),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                p.title.of(lang),
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: headingColor,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                p.price,
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: priceColor,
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
                            ],
                          ),
                        ),

                // Announcement / Festival Strip
                if (data.festivalBanners.isNotEmpty || data.settings.announcementEnabled) ...[
                  const SizedBox(height: 16),
                  BouncyTap(
                    onTap: data.festivalBanners.isNotEmpty
                        ? () => showFestivalBannerPopup(context, data.festivalBanners.first)
                        : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(18),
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
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF5252),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.campaign_rounded, color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data.festivalBanners.isNotEmpty
                                      ? (state.isTelugu
                                          ? data.festivalBanners.first.titleTe
                                          : data.festivalBanners.first.titleEn)
                                      : (state.isTelugu
                                          ? data.settings.announcementTitleTe
                                          : data.settings.announcementTitleEn),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                    color: headingColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  data.festivalBanners.isNotEmpty
                                      ? (state.isTelugu
                                          ? data.festivalBanners.first.subtitleTe
                                          : data.festivalBanners.first.subtitleEn)
                                      : (state.isTelugu
                                          ? data.settings.announcementBodyTe
                                          : data.settings.announcementBodyEn),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: subtextColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, size: 20, color: accentGreen),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 22),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 120),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.grid_view_rounded, size: 19, color: accentGreen),
                          const SizedBox(width: 7),
                          Text(
                            state.t('Browse by Category', 'వర్గాల వారీగా చూడండి'),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: headingColor,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => state.setTab(1),
                        child: Text(
                          '${state.t('View All', 'అన్నీ చూడండి')} >',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: accentGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 160),
                  child: Row(
                  children: [
                    _catTile(
                      context,
                      icon: Icons.water_drop_rounded,
                      label: state.t('Fresh\nNuts', 'తాజా\nకాయలు'),
                      onTap: () => onSelectCategory('fresh'),
                    ),
                    const SizedBox(width: 10),
                    _catTile(
                      context,
                      icon: Icons.opacity_rounded,
                      label: state.t('Oil &\nCopra', 'నూనె &\nకురిడీ'),
                      onTap: () => onSelectCategory('pantry'),
                    ),
                    const SizedBox(width: 10),
                    _catTile(
                      context,
                      icon: Icons.spa_rounded,
                      label: state.t('Eco &\nDecor', 'పందిరి &\nపీచు'),
                      onTap: () => onSelectCategory('eco'),
                    ),
                    const SizedBox(width: 10),
                    _catTile(
                      context,
                      icon: Icons.local_shipping_rounded,
                      label: state.t('Bulk\nLoads', 'బల్క్\nలోడ్లు'),
                      onTap: () => state.setTab(3),
                    ),
                  ],
                ),
                ),

                const SizedBox(height: 22),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 210),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.eco_rounded, size: 19, color: accentGreen),
                          const SizedBox(width: 7),
                          Text(
                            state.t('Harvested Today', 'నేటి తాజా పంట'),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: headingColor,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => state.setTab(1),
                        child: Text(
                          '${state.t('See All', 'అన్నీ చూడండి')} >',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: accentGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 260),
                  child: SizedBox(
                    height: 238,
                    child: state.isLoading
                        ? ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: 3,
                            separatorBuilder: (_, _) => const SizedBox(width: 12),
                            itemBuilder: (_, _) => const ShimmerBox(
                              width: 170,
                              height: 238,
                              borderRadius: BorderRadius.all(Radius.circular(20)),
                            ),
                          )
                        : ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: featured.length,
                            separatorBuilder: (_, _) => const SizedBox(width: 12),
                            itemBuilder: (ctx, i) {
                              final p = featured[i];
                              return BouncyTap(
                                onTap: () => showProductDetailSheet(context, p),
                                child: Container(
                          width: 170,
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
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              KsrImage(path: p.image, height: 120, width: double.infinity),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.title.of(lang),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                        color: headingColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      p.price,
                                      style: TextStyle(
                                        color: priceColor,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                                        const SizedBox(width: 3),
                                        Text(
                                          p.rating.toStringAsFixed(1),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: headingColor,
                                          ),
                                        ),
                                        const Spacer(),
                                        InkWell(
                                          onTap: () => state.addToCart(p),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                                            decoration: BoxDecoration(
                                              gradient: const LinearGradient(
                                                colors: [Color(0xFF2E9E40), Color(0xFF1B7A2B)],
                                              ),
                                              borderRadius: BorderRadius.circular(14),
                                            ),
                                            child: Text(
                                              '+ ${state.t('Add', 'వేయండి')}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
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
                ),

                const SizedBox(height: 22),
                // Delivery Zone Quick Card
                FadeSlideIn(
                  delay: const Duration(milliseconds: 320),
                  child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: isDark
                          ? [const Color(0xFF11381F), const Color(0xFF1A4F2B)]
                          : [const Color(0xFFBDF2BD), const Color(0xFFE8FAED)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: cardBorder, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: shadowColor,
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: pillBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const KsrBuddySvg(KsrBuddyIcon.delivery, size: 30),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.t('Fast Godavari Delivery', 'వేగవంతమైన గోదావరి డెలివరీ'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: headingColor,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              state.t(
                                'Ethakota • Rajahmundry • Amalapuram • Kakinada • Yanam',
                                'ఈతకోట • రాజమండ్రి • అమలాపురం • కాకినాడ • యానాం',
                              ),
                              style: TextStyle(
                                color: subtextColor,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton.filled(
                        onPressed: () => ApiService.openWhatsApp(
                          data.settings.whatsappPhone,
                          '${data.settings.whatsappGreeting}\nHi! I want to check delivery availability.',
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFF1B7A2B),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.chat_rounded),
                      ),
                    ],
                  ),
                ),
                ),

                const SizedBox(height: 14),
                // Daily Morning Subscription Banner
                FadeSlideIn(
                  delay: const Duration(milliseconds: 350),
                  child: BouncyTap(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(15),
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
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE65100),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.wb_twilight_rounded, color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.t('Daily Morning Subscription', 'రోజువారీ ఉదయం సబ్‌స్క్రిప్షన్'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                    color: headingColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.t(
                                    'Fresh tender coconuts at 6 AM • Save up to 10%',
                                    'ఉదయం 6 గంటలకు తాజా బొండాలు • 10% వరకు ఆదా',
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
                          Icon(Icons.arrow_forward_ios_rounded, size: 16, color: accentGreen),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 22),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 380),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.groups_rounded, size: 20, color: accentGreen),
                          const SizedBox(width: 7),
                          Text(
                            state.t('Trusted by Families & Mills', 'కస్టమర్ల అభిప్రాయాలు'),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: headingColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 420),
                  child: SizedBox(
                  height: 156,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: data.reviews.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (ctx, i) {
                      final r = data.reviews[i];
                      return Container(
                        width: 265,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: cardBorder, width: 1.4),
                          boxShadow: [
                            BoxShadow(
                              color: shadowColor,
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: List.generate(
                                r.rating,
                                (_) => const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Expanded(
                              child: Text(
                                '"${r.text.of(lang)}"',
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.38,
                                  color: isDark ? const Color(0xFFE2F5E6) : const Color(0xFF1F2937),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1B4D2B) : const Color(0xFFD9F2B4),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${r.name} • ${r.location}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? const Color(0xFFC8F7C5) : const Color(0xFF0E4A24),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                ),

                // PurlyEdit App Contributors Section (below Feedback & Ratings)
                const SizedBox(height: 20),
                _PurlyEditContributorsCard(
                  team: data.settings.teamShowcase,
                  onTap: () => showPurlyEditPopup(
                    context,
                    whatsappPhone: data.settings.whatsappPhone,
                  ),
                ),
                const SizedBox(height: 18),
              ]),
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

  void _showAiBuddySheet(BuildContext context, dynamic state) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipOval(
                  child: Image.asset('assets/images/coconut_buddy.png', width: 44, height: 44, fit: BoxFit.cover),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    state.t('KSR Coconut AI Buddy', 'KSR కోకోనట్ AI బడ్డీ'),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.storefront_rounded, color: Color(0xFF156E25)),
              title: Text(state.t("Check Today's Fresh Stock & Prices", 'నేటి తాజా స్టాక్ & ధరలు చూడండి')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.pop(ctx);
                state.setTab(1);
              },
            ),
            ListTile(
              leading: const Icon(Icons.local_shipping_rounded, color: Color(0xFF156E25)),
              title: Text(state.t('Delivery Zones (50 / 800 pcs & Rates)', 'డెలివరీ ప్రాంతాలు & ఛార్జీలు')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.pop(ctx);
                state.setTab(4);
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat_rounded, color: Color(0xFF156E25)),
              title: Text(state.t('Chat Directly on WhatsApp', 'WhatsApp లో నేరుగా మాట్లాడండి')),
              trailing: const Icon(Icons.open_in_new_rounded, size: 18),
              onTap: () {
                Navigator.pop(ctx);
                ApiService.openWhatsApp(
                  state.siteData.settings.whatsappPhone,
                  'Hi KSR Coconuts! I need help with fresh coconut pricing & delivery.',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showFarmStoryDialog(BuildContext context, dynamic state) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.t('From Our Farm To Your Family', 'మా తోట నుండి మీ కుటుంబానికి')),
        content: Text(
          state.t(
            'Harvested daily at 5:30 AM from our Ethakota coastal orchards in East Godavari — 100% natural, mineral-rich tender & mature coconuts delivered farm-direct.',
            'తూర్పు గోదావరి ఈతకోట తోటల నుండి ప్రతిరోజూ ఉదయం 5:30 గంటలకు కోసిన 100% సహజమైన కొబ్బరికాయలు నేరుగా మీ ఇంటి వద్దకే.',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.t('Close', 'మూసివేయి'))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              state.setTab(4);
            },
            child: Text(state.t('Explore Farm', 'తోట వివరాలు')),
          ),
        ],
      ),
    );
  }

  Future<void> _showSignOutSheet(BuildContext context, dynamic state) async {
    SoundService.tap();
    const lime = Color(0xFFA6F060);
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return SizedBox(
          height: MediaQuery.sizeOf(ctx).height * 0.88,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/farm_orchard.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.35, 0.75, 1.0],
                        colors: [
                          const Color(0xFF062812).withValues(alpha: 0.65),
                          const Color(0xFF072E14).withValues(alpha: 0.92),
                          const Color(0xFF062711).withValues(alpha: 0.96),
                          const Color(0xFF041A0B).withValues(alpha: 0.98),
                        ],
                      ),
                    ),
                  ),
                ),
                Particles(
                  type: ParticleType.leaves,
                  count: 8,
                  child: SafeArea(
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ClipOval(
                                    child: Image.asset(
                                      'assets/images/logo.jpg',
                                      width: 48,
                                      height: 48,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          Image.asset('assets/images/app_icon.png', width: 48, height: 48),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'KSR\nCOCONUTS™',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      height: 1.0,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  const Text(
                                    'FRESH FARM COCONUTS',
                                    style: TextStyle(
                                      color: Color(0xFFD5F5D8),
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.8,
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // Glowing Emerald Logout Card
                                  Container(
                                    width: double.infinity,
                                    constraints: const BoxConstraints(maxWidth: 400),
                                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [Color(0xFF104E24), Color(0xFF0A3718), Color(0xFF062510)],
                                      ),
                                      borderRadius: BorderRadius.circular(26),
                                      border: Border.all(
                                        color: lime.withValues(alpha: 0.65),
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: lime.withValues(alpha: 0.16),
                                          blurRadius: 22,
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Align(
                                          alignment: Alignment.topRight,
                                          child: InkWell(
                                            onTap: () {
                                              SoundService.tap();
                                              Navigator.pop(ctx, false);
                                            },
                                            borderRadius: BorderRadius.circular(999),
                                            child: Container(
                                              width: 30,
                                              height: 30,
                                              decoration: BoxDecoration(
                                                color: Colors.black.withValues(alpha: 0.25),
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white.withValues(alpha: 0.45),
                                                ),
                                              ),
                                              child: const Icon(
                                                Icons.close_rounded,
                                                color: Colors.white,
                                                size: 16,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            ClipOval(
                                              child: Image.asset(
                                                'assets/images/coconut_buddy.png',
                                                width: 84,
                                                height: 84,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, _, _) => const Icon(
                                                  Icons.eco_rounded,
                                                  color: lime,
                                                  size: 48,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Container(
                                                    width: 40,
                                                    height: 40,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: lime.withValues(alpha: 0.14),
                                                      border: Border.all(color: lime, width: 1.4),
                                                    ),
                                                    child: const Icon(
                                                      Icons.logout_rounded,
                                                      color: lime,
                                                      size: 20,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    state.t('Logout?', 'లాగ్ అవుట్ చేయాలా?'),
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 25,
                                                      fontWeight: FontWeight.w900,
                                                    ),
                                                  ),
                                                  Container(
                                                    width: 86,
                                                    height: 2.5,
                                                    margin: const EdgeInsets.only(top: 2, bottom: 6),
                                                    decoration: BoxDecoration(
                                                      color: lime,
                                                      borderRadius: BorderRadius.circular(4),
                                                    ),
                                                  ),
                                                  Text(
                                                    state.t(
                                                      'You will need to verify with an OTP on your next sign in.',
                                                      'తదుపరిసారి లాగిన్ అవ్వడానికి OTP ద్వారా ధృవీకరించాలి.',
                                                    ),
                                                    style: TextStyle(
                                                      color: Colors.white.withValues(alpha: 0.85),
                                                      fontSize: 12.5,
                                                      height: 1.35,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 18),
                                        PressScale(
                                          child: Container(
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(999),
                                              gradient: const LinearGradient(
                                                colors: [Color(0xFF46C97E), Color(0xFF84CC16)],
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: lime.withValues(alpha: 0.32),
                                                  blurRadius: 14,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: Material(
                                              color: Colors.transparent,
                                              child: InkWell(
                                                borderRadius: BorderRadius.circular(999),
                                                onTap: () => Navigator.pop(ctx, true),
                                                child: Padding(
                                                  padding: const EdgeInsets.symmetric(vertical: 13),
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      const Icon(Icons.logout_rounded,
                                                          color: Colors.white, size: 18),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        state.t('Logout', 'లాగ్ అవుట్'),
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 15.5,
                                                          fontWeight: FontWeight.w900,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        SizedBox(
                                          width: double.infinity,
                                          child: PressScale(
                                            child: OutlinedButton(
                                              onPressed: () {
                                                SoundService.tap();
                                                Navigator.pop(ctx, false);
                                              },
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: Colors.white,
                                                side: BorderSide(
                                                  color: lime.withValues(alpha: 0.45),
                                                ),
                                                padding: const EdgeInsets.symmetric(vertical: 13),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(999),
                                                ),
                                              ),
                                              child: Text(
                                                state.t('Cancel', 'రద్దు'),
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  ClipOval(
                                    child: Image.asset(
                                      'assets/images/coconut_buddy.png',
                                      width: 82,
                                      height: 82,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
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
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed == true) {
      await state.logout();
      await SoundService.signOut();
    }
  }

  void _showNotificationsSheet(BuildContext context) {
    final state = AppStateScope.of(context);
    state.markNotificationsRead();
    String selectedFilter = 'all';

    String formatAgo(DateTime dt) {
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 2) return 'Now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    }

    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (ctx, _, _) => StatefulBuilder(
          builder: (ctx, setPageState) {
            final allNotifs = state.appNotifications;
            final offerNotifs = allNotifs
                .where((n) => n.type == 'offer' || n.type == 'price_drop')
                .toList();
            final updateNotifs = allNotifs
                .where((n) => n.type == 'general' || n.type == 'order')
                .toList();
            final otherNotifs = allNotifs
                .where((n) =>
                    n.type != 'offer' &&
                    n.type != 'price_drop' &&
                    n.type != 'general' &&
                    n.type != 'order')
                .toList();

            final visibleNotifs = switch (selectedFilter) {
              'offers' => offerNotifs,
              'updates' => updateNotifs,
              'others' => otherNotifs,
              _ => allNotifs,
            };

            return Scaffold(
              backgroundColor: const Color(0xFF062712),
              body: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/farm_orchard.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.25, 0.65, 1.0],
                          colors: [
                            const Color(0xFF062912).withValues(alpha: 0.45),
                            const Color(0xFF072E14).withValues(alpha: 0.90),
                            const Color(0xFF062711).withValues(alpha: 0.96),
                            const Color(0xFF041C0C).withValues(alpha: 0.98),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Particles(
                    type: ParticleType.leaves,
                    count: 10,
                    child: SafeArea(
                      child: Column(
                        children: [
                          // Top Bar + Centered Bell & Title
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () => Navigator.pop(ctx),
                                      borderRadius: BorderRadius.circular(999),
                                      child: Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.35),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.35),
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.arrow_back_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    const Icon(
                                      Icons.notifications_active_rounded,
                                      color: Color(0xFFBEF264),
                                      size: 32,
                                    ),
                                    const Spacer(),
                                    if (allNotifs.isNotEmpty)
                                      PopupMenuButton<String>(
                                        icon: const Icon(Icons.more_horiz_rounded, color: Colors.white),
                                        onSelected: (val) async {
                                          if (val == 'read') {
                                            await state.markNotificationsRead();
                                            setPageState(() {});
                                          } else if (val == 'clear') {
                                            await state.clearAllNotifications();
                                            setPageState(() {});
                                          }
                                        },
                                        itemBuilder: (_) => [
                                          PopupMenuItem(
                                            value: 'read',
                                            child: Text(state.t('Read All', 'అన్నీ చదివాను')),
                                          ),
                                          PopupMenuItem(
                                            value: 'clear',
                                            child: Text(state.t('Delete All', 'అన్నీ తొలగించు')),
                                          ),
                                        ],
                                      )
                                    else
                                      const SizedBox(width: 38),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  state.t('Notifications', 'నోటిఫికేషన్లు'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 25,
                                    fontWeight: FontWeight.w900,
                                    shadows: [Shadow(color: Colors.black45, blurRadius: 8)],
                                  ),
                                ),
                                Text(
                                  state.t('Farm Alerts & Offers', 'తోట అలర్ట్స్ & ఆఫర్లు'),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Filter Tabs Row
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
                            child: Row(
                              children: [
                                _notifFilterChip(
                                  icon: Icons.notifications_rounded,
                                  label: '${state.t('All', 'అన్నీ')} (${allNotifs.length})',
                                  active: selectedFilter == 'all',
                                  onTap: () => setPageState(() => selectedFilter = 'all'),
                                ),
                                const SizedBox(width: 8),
                                _notifFilterChip(
                                  icon: Icons.local_offer_outlined,
                                  label: '${state.t('Offers', 'ఆఫర్లు')} (${offerNotifs.length})',
                                  active: selectedFilter == 'offers',
                                  onTap: () => setPageState(() => selectedFilter = 'offers'),
                                ),
                                const SizedBox(width: 8),
                                _notifFilterChip(
                                  icon: Icons.campaign_outlined,
                                  label: '${state.t('Updates', 'అప్‌డేట్లు')} (${updateNotifs.length})',
                                  active: selectedFilter == 'updates',
                                  onTap: () => setPageState(() => selectedFilter = 'updates'),
                                ),
                                const SizedBox(width: 8),
                                _notifFilterChip(
                                  icon: Icons.more_horiz_rounded,
                                  label: state.t('Others', 'ఇతరాలు'),
                                  active: selectedFilter == 'others',
                                  onTap: () => setPageState(() => selectedFilter = 'others'),
                                ),
                              ],
                            ),
                          ),

                          // Notifications List
                          Expanded(
                            child: visibleNotifs.isNotEmpty
                                ? ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                                    itemCount: visibleNotifs.length,
                                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                                    itemBuilder: (_, idx) {
                                      final n = visibleNotifs[idx];
                                      final ago = formatAgo(n.createdAt);
                                      return Dismissible(
                                        key: ValueKey('notif_${n.id}'),
                                        direction: DismissDirection.horizontal,
                                        onDismissed: (_) async {
                                          await state.deleteNotification(n.id);
                                          if (ctx.mounted) setPageState(() {});
                                        },
                                        background: Container(
                                          alignment: Alignment.centerLeft,
                                          padding: const EdgeInsets.symmetric(horizontal: 18),
                                          decoration: BoxDecoration(
                                            color: Colors.redAccent.withValues(alpha: 0.8),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: const Icon(Icons.delete_sweep_rounded, color: Colors.white),
                                        ),
                                        secondaryBackground: Container(
                                          alignment: Alignment.centerRight,
                                          padding: const EdgeInsets.symmetric(horizontal: 18),
                                          decoration: BoxDecoration(
                                            color: Colors.redAccent.withValues(alpha: 0.8),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: const Icon(Icons.delete_sweep_rounded, color: Colors.white),
                                        ),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(20),
                                            gradient: const LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [Color(0xFF135C2A), Color(0xFF0B3F1B), Color(0xFF072B13)],
                                            ),
                                            border: Border.all(
                                              color: const Color(0xFF9EE83B).withValues(alpha: 0.65),
                                              width: 1.3,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(alpha: 0.28),
                                                blurRadius: 14,
                                                offset: const Offset(0, 6),
                                              ),
                                            ],
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          child: Stack(
                                            children: [
                                              Positioned(
                                                right: 6,
                                                bottom: 6,
                                                child: Opacity(
                                                  opacity: 0.9,
                                                  child: ClipOval(
                                                    child: Image.asset(
                                                      'assets/images/coconut_buddy.png',
                                                      width: 58,
                                                      height: 58,
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
                                                child: Row(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    ClipRRect(
                                                      borderRadius: BorderRadius.circular(12),
                                                      child: Image.asset(
                                                        'assets/images/logo.jpg',
                                                        width: 44,
                                                        height: 44,
                                                        fit: BoxFit.cover,
                                                        errorBuilder: (_, _, _) => const Icon(
                                                          Icons.eco_rounded,
                                                          color: Color(0xFF9EE83B),
                                                          size: 30,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 11),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              Expanded(
                                                                child: Text(
                                                                  n.title,
                                                                  style: const TextStyle(
                                                                    color: Colors.white,
                                                                    fontWeight: FontWeight.w900,
                                                                    fontSize: 14.5,
                                                                  ),
                                                                ),
                                                              ),
                                                              const SizedBox(width: 6),
                                                              Text(
                                                                ago,
                                                                style: const TextStyle(
                                                                  color: Color(0xFFD5F5D8),
                                                                  fontSize: 11,
                                                                  fontWeight: FontWeight.w700,
                                                                ),
                                                              ),
                                                              const SizedBox(width: 4),
                                                              if (ago == 'Now')
                                                                Container(
                                                                  width: 7,
                                                                  height: 7,
                                                                  decoration: const BoxDecoration(
                                                                    color: Color(0xFF9EE83B),
                                                                    shape: BoxShape.circle,
                                                                  ),
                                                                ),
                                                              const SizedBox(width: 6),
                                                              InkWell(
                                                                onTap: () async {
                                                                  await state.deleteNotification(n.id);
                                                                  if (ctx.mounted) setPageState(() {});
                                                                },
                                                                child: const Icon(
                                                                  Icons.close_rounded,
                                                                  size: 18,
                                                                  color: Colors.white70,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          const SizedBox(height: 4),
                                                          Container(
                                                            height: 2,
                                                            width: 54,
                                                            decoration: BoxDecoration(
                                                              borderRadius: BorderRadius.circular(4),
                                                              gradient: const LinearGradient(
                                                                colors: [Color(0xFF9EE83B), Color(0xFFFDE047)],
                                                              ),
                                                            ),
                                                          ),
                                                          const SizedBox(height: 6),
                                                          Padding(
                                                            padding: const EdgeInsets.only(right: 54),
                                                            child: Text(
                                                              n.message,
                                                              style: const TextStyle(
                                                                color: Color(0xFFEAF7EB),
                                                                fontSize: 12.5,
                                                                height: 1.35,
                                                              ),
                                                            ),
                                                          ),
                                                          const SizedBox(height: 8),
                                                          Row(
                                                            children: [
                                                              Container(
                                                                padding: const EdgeInsets.symmetric(
                                                                    horizontal: 8, vertical: 3),
                                                                decoration: BoxDecoration(
                                                                  color: const Color(0xFFE8F6B2),
                                                                  borderRadius: BorderRadius.circular(999),
                                                                ),
                                                                child: const Text(
                                                                  '💚 KSR COCONUTS',
                                                                  style: TextStyle(
                                                                    color: Color(0xFF0A3817),
                                                                    fontSize: 9.5,
                                                                    fontWeight: FontWeight.w900,
                                                                  ),
                                                                ),
                                                              ),
                                                              const SizedBox(width: 7),
                                                              const Flexible(
                                                                child: Text(
                                                                  'Freshness You Can Trust! 🥥',
                                                                  overflow: TextOverflow.ellipsis,
                                                                  style: TextStyle(
                                                                    color: Color(0xFFD5F5D8),
                                                                    fontSize: 10.5,
                                                                    fontStyle: FontStyle.italic,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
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
                                  )
                                : ListView(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF0C3B1A).withValues(alpha: 0.9),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: const Color(0xFF9EE83B).withValues(alpha: 0.45),
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            ListTile(
                                              contentPadding: EdgeInsets.zero,
                                              leading: CircleAvatar(
                                                backgroundColor: const Color(0xFF9EE83B).withValues(alpha: 0.2),
                                                child: const Icon(Icons.wb_sunny_rounded, color: Color(0xFFBEF264)),
                                              ),
                                              title: Text(
                                                state.t('5:30 AM Harvest Ready', 'ఉదయం 5:30 తాజా పంట సిద్ధం'),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              subtitle: Text(
                                                state.t(
                                                  'Fresh tender coconuts & cold-pressed oil in stock today.',
                                                  'నేడు తాజా బొండాలు & గానుగ నూనె అందుబాటులో ఉన్నాయి.',
                                                ),
                                                style: const TextStyle(color: Color(0xFFD5F5D8), fontSize: 12),
                                              ),
                                            ),
                                            const Divider(color: Colors.white12),
                                            ListTile(
                                              contentPadding: EdgeInsets.zero,
                                              leading: CircleAvatar(
                                                backgroundColor: const Color(0xFF9EE83B).withValues(alpha: 0.2),
                                                child: const Icon(Icons.local_offer_rounded, color: Color(0xFFFDE047)),
                                              ),
                                              title: Text(
                                                state.t('Use code GODAVARI10', 'GODAVARI10 కోడ్ వాడండి'),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              subtitle: Text(
                                                state.t(
                                                  'Get 10% off in your Harvest Bag & Morning Plans.',
                                                  'మీ బ్యాగ్ & ఉదయం ప్లాన్‌పై 10% తగ్గింపు పొందండి.',
                                                ),
                                                style: const TextStyle(color: Color(0xFFD5F5D8), fontSize: 12),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                          ),

                          // Bottom Coconut Buddy Speech Banner
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                ClipOval(
                                  child: Image.asset(
                                    'assets/images/coconut_buddy.png',
                                    width: 78,
                                    height: 78,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.eco_rounded,
                                      color: Color(0xFFBEF264),
                                      size: 46,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0B3A19).withValues(alpha: 0.92),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: const Color(0xFF9EE83B).withValues(alpha: 0.65),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF9EE83B).withValues(alpha: 0.16),
                                          blurRadius: 14,
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF9EE83B).withValues(alpha: 0.2),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.notifications_active_rounded,
                                            color: Color(0xFFBEF264),
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                state.t('Stay Updated!', 'అప్‌డేట్‌గా ఉండండి!'),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 13.5,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                state.t(
                                                  'Get the latest farm alerts, offers and seasonal updates from KSR Coconuts.',
                                                  'KSR కోకోనట్స్ నుండి తాజా అలర్ట్లు, ఆఫర్లు పొందండి.',
                                                ),
                                                style: const TextStyle(
                                                  color: Color(0xFFD5F5D8),
                                                  fontSize: 11,
                                                  height: 1.25,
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
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        transitionsBuilder: (_, anim, _, child) => FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  Widget _notifFilterChip({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  colors: [Color(0xFFD9F99D), Color(0xFFBEF264), Color(0xFF84CC16)],
                )
              : null,
          color: active ? null : const Color(0xFF0A3217).withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active
                ? const Color(0xFFBEF264)
                : const Color(0xFF9EE83B).withValues(alpha: 0.35),
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: const Color(0xFFA3E635).withValues(alpha: 0.45),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: active ? const Color(0xFF082E15) : const Color(0xFFD5F5D8),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: active ? const Color(0xFF082E15) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _catTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: BouncyTap(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF0F2D19).withValues(alpha: 0.92)
                : Colors.white.withValues(alpha: 0.97),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF2E7D32).withValues(alpha: 0.55)
                  : const Color(0xFF81C784),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.35)
                    : const Color(0xFF1B5E20).withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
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
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: isDark ? const Color(0xFF66BB6A) : const Color(0xFF156E25),
                      size: 20,
                    ),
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
              const SizedBox(height: 7),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  color: isDark ? const Color(0xFFE8FAED) : const Color(0xFF154B1B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardTileCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DashboardTileCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isDark ? const Color(0xFFE8FAED) : const Color(0xFF0B3B13);
    final subColor = isDark ? const Color(0xFFA7D7B2) : const Color(0xFF1F4D27);
    final accentGreen = isDark ? const Color(0xFF66BB6A) : const Color(0xFF156E25);

    return BouncyTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF0F2D19).withValues(alpha: 0.92)
              : Colors.white.withValues(alpha: 0.97),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? const Color(0xFF2E7D32).withValues(alpha: 0.55)
                : const Color(0xFF81C784),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.35)
                  : const Color(0xFF1B5E20).withValues(alpha: 0.12),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -2,
              top: -2,
              child: ClipOval(
                child: Image.asset(
                  'assets/images/coconut_buddy.png',
                  width: 26,
                  height: 26,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: accentGreen, size: 26),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                              color: headingColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: subColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF143820) : const Color(0xFFE8F5E9),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF2E7D32).withValues(alpha: 0.45)
                              : const Color(0xFF1B5E20).withValues(alpha: 0.12),
                        ),
                      ),
                      child: Icon(Icons.chevron_right_rounded, size: 17, color: headingColor),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RateHighlightCard extends StatelessWidget {
  final ProductItem product;
  final String lang;
  final VoidCallback onTap;

  const _RateHighlightCard({
    required this.product,
    required this.lang,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BouncyTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF0F2D19).withValues(alpha: 0.92)
              : Colors.white.withValues(alpha: 0.97),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark
                ? const Color(0xFF2E7D32).withValues(alpha: 0.55)
                : const Color(0xFF81C784),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.35)
                  : const Color(0xFF1B5E20).withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            KsrImage(
              path: product.image,
              width: 48,
              height: 48,
              borderRadius: BorderRadius.circular(12),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title.of(lang),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFFE8FAED) : const Color(0xFF154B1B),
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    product.price,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: isDark ? const Color(0xFFFF8A80) : const Color(0xFFC62828),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PurlyEditContributorsCard extends StatelessWidget {
  final TeamShowcaseConfig team;
  final VoidCallback onTap;

  const _PurlyEditContributorsCard({required this.team, required this.onTap});

  static const _forest = Color(0xFF0E4A24);
  static const _forestDeep = Color(0xFF082E15);
  static const _limePill = Color(0xFFD9F2B4);

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'K';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _showContributorModal(
    BuildContext context, {
    required PurlyMember member,
    required IconData roleIcon,
  }) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: member.name,
      barrierColor: Colors.black.withValues(alpha: 0.58),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (ctx, _, _) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: _forest.withValues(alpha: 0.25),
                    blurRadius: 32,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  // Bottom-right coconut accent
                  Positioned(
                    right: -6,
                    bottom: -6,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.asset(
                        'assets/images/fresh_tender_coconut.png',
                        width: 96,
                        height: 82,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Curved Green Wave Header + Overlapping Circular Photo
                      Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.bottomCenter,
                        children: [
                          Container(
                            height: 118,
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [_forestDeep, _forest, Color(0xFF2E7D32)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.elliptical(240, 28),
                                bottomRight: Radius.elliptical(140, 16),
                              ),
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  left: -10,
                                  top: 8,
                                  child: Icon(
                                    Icons.park_rounded,
                                    size: 86,
                                    color: Colors.white.withValues(alpha: 0.10),
                                  ),
                                ),
                                Positioned(
                                  right: 12,
                                  top: 12,
                                  child: InkWell(
                                    onTap: () => Navigator.pop(ctx),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.35),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white70, width: 1.2),
                                      ),
                                      child: const Icon(Icons.close_rounded, color: Colors.white, size: 17),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            bottom: -42,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 92,
                                  height: 92,
                                  padding: const EdgeInsets.all(3.5),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        color: _forest.withValues(alpha: 0.22),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: member.photoUrl.isNotEmpty
                                        ? KsrImage(
                                            path: member.photoUrl,
                                            width: 85,
                                            height: 85,
                                            fit: BoxFit.cover,
                                          )
                                        : Container(
                                            color: const Color(0xFFE0F2E0),
                                            alignment: Alignment.center,
                                            child: Text(
                                              _initials(member.name),
                                              style: const TextStyle(
                                                fontSize: 26,
                                                fontWeight: FontWeight.w900,
                                                color: _forest,
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 2,
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF22C55E),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 2),
                                    ),
                                    child: Icon(roleIcon, size: 14, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 52),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
                        child: Column(
                          children: [
                            Text(
                              member.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: _forestDeep,
                              ),
                            ),
                            if (member.role.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _limePill,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  member.role,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: _forest,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Text(
                              member.bio.isNotEmpty
                                  ? member.bio
                                  : 'Valued contributor to KSR Coconuts™ Official App & Platform.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                color: Color(0xFF334155),
                              ),
                            ),
                            const SizedBox(height: 18),
                            InkWell(
                              onTap: () {
                                Navigator.pop(ctx);
                                onTap();
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(7),
                                    child: Image.asset(
                                      'assets/images/purlyedit_logo.png',
                                      width: 24,
                                      height: 24,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => const Icon(Icons.auto_awesome_rounded, size: 20, color: Color(0xFFE11D48)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'PurlyEdit Studio',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF1E293B),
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
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(scale: Tween(begin: 0.88, end: 1.0).animate(curved), child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final members = team.purlyMembers;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF0E2B18), const Color(0xFF133820)]
              : [const Color(0xFFF3FAF3), const Color(0xFFE5F4E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF2E7D32).withValues(alpha: 0.45) : const Color(0xFFD0E8D0),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withValues(alpha: 0.35) : _forest.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Image.asset(
                    'assets/images/purlyedit_logo.png',
                    width: 46,
                    height: 46,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(Icons.auto_awesome_rounded, color: Color(0xFFE11D48), size: 24),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1B4D2B) : _limePill,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          team.purlySubtitle,
                          style: TextStyle(
                            color: isDark ? const Color(0xFFC8F7C5) : _forest,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.9,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'App Contributors',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: isDark ? const Color(0xFFE8FAED) : _forestDeep,
                        ),
                      ),
                      Text(
                        team.purlyTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? const Color(0xFFA7D7B2) : const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.open_in_new_rounded,
                  size: 18,
                  color: isDark ? const Color(0xFF66BB6A) : _forest,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.0,
            ),
            itemCount: members.length,
            itemBuilder: (_, idx) {
              final m = members[idx];
              final isLead = idx == 0;
              final roleIcon = isLead
                  ? Icons.code_rounded
                  : (idx == 1 ? Icons.workspace_premium_rounded : Icons.groups_rounded);
              return _BentoContributorTile(
                index: idx,
                initials: _initials(m.name),
                name: m.name,
                role: m.role,
                photoUrl: m.photoUrl,
                highlight: isLead,
                onTap: () => _showContributorModal(context, member: m, roleIcon: roleIcon),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BentoContributorTile extends StatelessWidget {
  final int index;
  final String initials;
  final String name;
  final String role;
  final String photoUrl;
  final bool highlight;
  final VoidCallback onTap;

  const _BentoContributorTile({
    required this.index,
    required this.initials,
    required this.name,
    required this.role,
    required this.photoUrl,
    required this.highlight,
    required this.onTap,
  });

  static const _forest = Color(0xFF0E4A24);
  static const _forestDeep = Color(0xFF082E15);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 280 + (index * 80)),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, (1 - t) * 10), child: child),
        );
      },
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF0A2112)
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: highlight
                  ? const Color(0xFF65A30D)
                  : (Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF2E7D32).withValues(alpha: 0.45)
                      : const Color(0xFFD5E9D5)),
              width: highlight ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF143820)
                    : const Color(0xFFE0F2E0),
                child: photoUrl.isNotEmpty
                    ? ClipOval(
                        child: KsrImage(
                          path: photoUrl,
                          width: 38,
                          height: 38,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Text(
                        initials,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFFC8F7C5)
                              : _forest,
                        ),
                      ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFFE8FAED)
                            : _forestDeep,
                        height: 1.1,
                      ),
                    ),
                    if (role.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF1B4D2B)
                              : (highlight ? const Color(0xFFD9F2B4) : const Color(0xFFECF7EC)),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 8.8,
                            fontWeight: FontWeight.w800,
                            color: Theme.of(context).brightness == Brightness.dark
                                ? const Color(0xFFC8F7C5)
                                : _forest,
                          ),
                        ),
                      ),
                    ],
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

class _AppUpdateBannerCard extends StatefulWidget {
  final AppUpdateConfig config;
  final bool isTelugu;

  const _AppUpdateBannerCard({
    required this.config,
    required this.isTelugu,
  });

  @override
  State<_AppUpdateBannerCard> createState() => _AppUpdateBannerCardState();
}

class _AppUpdateBannerCardState extends State<_AppUpdateBannerCard> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    if (_dismissed && !widget.config.forceUpdate) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final title = widget.isTelugu && widget.config.titleTe.isNotEmpty
        ? widget.config.titleTe
        : widget.config.titleEn;
    final msg = widget.isTelugu && widget.config.messageTe.isNotEmpty
        ? widget.config.messageTe
        : widget.config.messageEn;
    final cta = widget.isTelugu && widget.config.ctaTe.isNotEmpty
        ? widget.config.ctaTe
        : widget.config.ctaEn;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cs.primary.withValues(alpha: 0.18),
            cs.secondary.withValues(alpha: 0.10),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.primary.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.system_update_rounded, color: cs.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                          ),
                        ),
                        if (widget.config.latestVersion.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: cs.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'v${widget.config.latestVersion}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: cs.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      msg,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurface.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
              ),
              if (!widget.config.forceUpdate)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() => _dismissed = true),
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => ApiService.openExternalUrl(widget.config.storeUrl),
              icon: const Icon(Icons.download_rounded, size: 17),
              label: Text(cta),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminPortalIconButton extends StatefulWidget {
  final String tooltip;
  final VoidCallback onTap;

  const _AdminPortalIconButton({
    required this.tooltip,
    required this.onTap,
  });

  @override
  State<_AdminPortalIconButton> createState() => _AdminPortalIconButtonState();
}

class _AdminPortalIconButtonState extends State<_AdminPortalIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: AnimatedBuilder(
        animation: _pulseCtrl,
        builder: (context, child) {
          final glow = 0.25 + (_pulseCtrl.value * 0.45);
          return InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF059669)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withValues(alpha: glow),
                    blurRadius: 8 + (_pulseCtrl.value * 6),
                    spreadRadius: _pulseCtrl.value * 1.2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.admin_panel_settings_rounded,
                size: 18,
                color: Color(0xFF032217),
              ),
            ),
          );
        },
      ),
    );
  }
}
