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
import 'orders_screen.dart';
import 'subscription_screen.dart';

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

    return Particles(
      type: particleType,
      count: 16,
      child: RefreshIndicator(
        onRefresh: state.refreshSiteData,
        child: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 235,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            surfaceTintColor: Colors.transparent,
            titleSpacing: 16,
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  KsrImage(
                    path: data.settings.heroImage.isNotEmpty
                        ? data.settings.heroImage
                        : 'assets/images/farm_orchard.png',
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.92),
                          Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.25),
                          Theme.of(context).scaffoldBackgroundColor,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            title: Row(
              children: [
                const KsrImage(
                  path: 'assets/images/app_icon.png',
                  width: 38,
                  height: 38,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'KSR Coconuts',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleLarge?.copyWith(fontSize: 17),
                      ),
                      Row(
                        children: [
                          Icon(Icons.location_on_rounded, size: 12, color: cs.secondary),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              state.t('Ethakota, East Godavari', 'ఈతకోట, తూర్పు గోదావరి'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tt.bodySmall?.copyWith(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: state.t('Notifications', 'నోటిఫికేషన్లు'),
                visualDensity: VisualDensity.compact,
                onPressed: () => _showNotificationsSheet(context),
                icon: Badge(
                  isLabelVisible: state.unreadNotificationCount > 0,
                  label: Text('${state.unreadNotificationCount}'),
                  child: const Icon(Icons.notifications_none_rounded, size: 20),
                ),
              ),
              IconButton(
                tooltip: state.t('My Orders', 'నా ఆర్డర్లు'),
                visualDensity: VisualDensity.compact,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OrdersScreen()),
                ),
                icon: Badge(
                  isLabelVisible: state.orders.isNotEmpty,
                  label: Text('${state.orders.length}'),
                  child: const Icon(Icons.receipt_long_rounded, size: 19),
                ),
              ),
              TextButton(
                onPressed: state.toggleLanguage,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 36),
                ),
                child: Text(
                  state.isTelugu ? 'EN' : 'తెలుగు',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: cs.primary,
                    fontSize: 13,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: state.t('Menu', 'మెనూ'),
                icon: const Icon(Icons.more_vert_rounded, size: 21),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                onSelected: (value) {
                  if (value == 'admin') {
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
              const SizedBox(width: 2),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 84),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (data.settings.appUpdate.enabled)
                  _AppUpdateBannerCard(
                    config: data.settings.appUpdate,
                    isTelugu: state.isTelugu,
                  ),
                // Live Sync / Offline Status Pill
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: data.source == 'mongodb'
                              ? cs.tertiary.withValues(alpha: 0.14)
                              : cs.secondary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              data.source == 'mongodb'
                                  ? Icons.cloud_done_rounded
                                  : Icons.cloud_off_rounded,
                              size: 14,
                              color: data.source == 'mongodb' ? cs.tertiary : cs.secondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              data.source == 'mongodb'
                                  ? state.t('Live Farm Sync', 'లైవ్ ఫార్మ్ సింక్')
                                  : state.t('Offline • Cached Prices', 'ఆఫ్‌లైన్ • సేవ్ చేసిన ధరలు'),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: data.source == 'mongodb' ? cs.tertiary : cs.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      if (data.source != 'mongodb')
                        TextButton.icon(
                          onPressed: state.isLoading ? null : state.refreshSiteData,
                          icon: const Icon(Icons.refresh_rounded, size: 15),
                          label: Text(
                            state.isLoading
                                ? state.t('Syncing...', 'సింక్...')
                                : state.t('Retry', 'మళ్లీ ప్రయత్నించండి'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                    ],
                  ),
                ),

                // Editorial Hero Card
                FadeSlideIn(
                  delay: const Duration(milliseconds: 40),
                  child: Container(
                    height: 205,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: cs.outline),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      KsrImage(
                        path: data.settings.heroImage.isNotEmpty
                            ? data.settings.heroImage
                            : 'assets/images/farm_orchard.png',
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.15),
                              Colors.black.withValues(alpha: 0.78),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: cs.secondary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                switch (seasonal) {
                                  SeasonalTheme.winter => state.t('❄️ WINTER HARVEST SPECIAL', '❄️ శీతాకాలపు తాజా పంట'),
                                  SeasonalTheme.christmas => state.t('🎄 MERRY CHRISTMAS • FRESH HARVEST', '🎄 క్రిస్మస్ శుభాకాంక్షలు'),
                                  SeasonalTheme.newYear => state.t('🎆 HAPPY NEW YEAR • 2027 HARVEST', '🎆 నూతన సంవత్సర శుభాకాంక్షలు'),
                                  SeasonalTheme.pongal => state.t('🌾 HAPPY PONGAL & SANKRANTI', '🌾 సంక్రాంతి శుభాకాంక్షలు'),
                                  SeasonalTheme.standard => state.t('5:30 AM FARM HARVEST', 'ఉదయం 5:30 తాజా కోత'),
                                },
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              state.t(
                                'Pure Godavari Coconuts,\nDelivered Farm-Direct.',
                                'స్వచ్ఛమైన గోదావరి కొబ్బరి,\nనేరుగా తోట నుండి మీ ఇంటికి.',
                              ),
                              style: tt.headlineMedium?.copyWith(
                                color: Colors.white,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                ElevatedButton(
                                  onPressed: () => state.setTab(1),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF143D2B),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    minimumSize: Size.zero,
                                  ),
                                  child: Text(state.t('Shop Market', 'మార్కెట్ చూడండి')),
                                ),
                                const SizedBox(width: 10),
                                OutlinedButton(
                                  onPressed: () => state.setTab(3),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(color: Colors.white70),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    minimumSize: Size.zero,
                                  ),
                                  child: Text(state.t('Bulk Orders', 'హోల్‌సేల్')),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                ),

                const SizedBox(height: 14),
                // Live Harvest Price Ticker + Share Rate Card
                FadeSlideIn(
                  delay: const Duration(milliseconds: 80),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            state.t('Today\'s Harvest Rates', 'నేటి కొబ్బరి ధరలు'),
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              final lines = data.products
                                  .map((p) => '• ${p.title.en}: *${p.price}*')
                                  .join('\n');
                              final msg =
                                  '🌴 *KSR COCONUTS™ — TODAY\'S RATE CARD*\n'
                                  '📍 Ethakota, East Godavari\n\n$lines\n\n'
                                  'Direct Farm-to-Door Delivery!';
                              ApiService.openWhatsApp(data.settings.whatsappPhone, msg);
                            },
                            icon: const Icon(Icons.share_rounded, size: 15),
                            label: Text(
                              state.t('Share Rates', 'ధరలు షేర్'),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: data.products.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (ctx, i) {
                            final p = data.products[i];
                            return BouncyTap(
                              onTap: () => showProductDetailSheet(context, p),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: cs.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: cs.outline),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      p.title.of(lang),
                                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      p.price,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: cs.secondary,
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
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cs.secondary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: cs.secondary.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: cs.secondary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.campaign_rounded, color: Colors.white, size: 20),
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
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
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
                                  style: tt.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (data.festivalBanners.isNotEmpty)
                            Icon(Icons.open_in_new_rounded, size: 16, color: cs.secondary),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 22),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 120),
                  child: Text(
                    state.t('Browse by Category', 'వర్గాల వారీగా చూడండి'),
                    style: tt.titleLarge,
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

                const SizedBox(height: 24),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 210),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        state.t('Harvested Today', 'నేటి తాజా పంట'),
                        style: tt.titleLarge,
                      ),
                      TextButton(
                        onPressed: () => state.setTab(1),
                        child: Text(state.t('See All', 'అన్నీ చూడండి')),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 260),
                  child: SizedBox(
                    height: 235,
                    child: state.isLoading
                        ? ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: 3,
                            separatorBuilder: (_, _) => const SizedBox(width: 12),
                            itemBuilder: (_, _) => const ShimmerBox(
                              width: 170,
                              height: 235,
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
                            color: cs.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: cs.outline),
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
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      p.price,
                                      style: TextStyle(
                                        color: cs.secondary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.star_rounded, color: Colors.amber, size: 15),
                                        const SizedBox(width: 3),
                                        Text(
                                          p.rating.toStringAsFixed(1),
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                        ),
                                        const Spacer(),
                                        InkWell(
                                          onTap: () => state.addToCart(p),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                            decoration: BoxDecoration(
                                              color: cs.primary,
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              '+ ${state.t('Add', 'వేయండి')}',
                                              style: TextStyle(
                                                color: cs.onPrimary,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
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

                const SizedBox(height: 24),
                // Delivery Zone Quick Card
                FadeSlideIn(
                  delay: const Duration(milliseconds: 320),
                  child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.t('Fast Godavari Delivery', 'వేగవంతమైన గోదావరి డెలివరీ'),
                              style: tt.titleLarge?.copyWith(color: cs.onPrimary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              state.t(
                                'Ethakota • Rajahmundry • Amalapuram • Kakinada • Yanam',
                                'ఈతకోట • రాజమండ్రి • అమలాపురం • కాకినాడ • యానాం',
                              ),
                              style: TextStyle(
                                color: cs.onPrimary.withValues(alpha: 0.85),
                                fontSize: 12,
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
                          backgroundColor: cs.onPrimary,
                          foregroundColor: cs.primary,
                        ),
                        icon: const Icon(Icons.chat_rounded),
                      ),
                    ],
                  ),
                ),
                ),

                const SizedBox(height: 16),
                // Daily Morning Subscription Banner
                FadeSlideIn(
                  delay: const Duration(milliseconds: 350),
                  child: BouncyTap(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cs.secondary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: cs.secondary.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: cs.secondary,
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
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.t(
                                    'Fresh tender coconuts at 6 AM • Save up to 10%',
                                    'ఉదయం 6 గంటలకు తాజా బొండాలు • 10% వరకు ఆదా',
                                  ),
                                  style: tt.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios_rounded, size: 16, color: cs.secondary),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 380),
                  child: Text(
                    state.t('Trusted by Families & Mills', 'కస్టమర్ల అభిప్రాయాలు'),
                    style: tt.titleLarge,
                  ),
                ),
                const SizedBox(height: 10),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 420),
                  child: SizedBox(
                  height: 150,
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
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: cs.outline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: List.generate(
                                r.rating,
                                (_) => const Icon(Icons.star_rounded, color: Colors.amber, size: 15),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Expanded(
                              child: Text(
                                '"${r.text.of(lang)}"',
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, height: 1.4),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${r.name} • ${r.location}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: cs.primary,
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
              ]),
            ),
          ),
        ],
      ),
    ),
    );
  }

  Future<void> _showSignOutSheet(BuildContext context, dynamic state) async {
    SoundService.tap();
    final tt = Theme.of(context).textTheme;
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
            child: CyberLeafSparkleBackground(
              child: SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: const Color(0xFFE0B45A).withValues(alpha: 0.75),
                                    width: 1.6,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.32),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.asset(
                                  'assets/images/app_icon.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(height: 22),
                              Container(
                                width: double.infinity,
                                constraints: const BoxConstraints(maxWidth: 400),
                                padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: const Color(0xFFA6F060).withValues(alpha: 0.38),
                                    width: 1.2,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      state.t('Logout?', 'లాగ్ అవుట్ చేయాలా?'),
                                      style: tt.headlineMedium?.copyWith(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      state.t(
                                        'You will need to verify with an OTP on your next sign in.',
                                        'తదుపరిసారి లాగిన్ అవ్వడానికి OTP ద్వారా ధృవీకరించాలి.',
                                      ),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.8),
                                        fontSize: 13.5,
                                        height: 1.4,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    PressScale(
                                      child: Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(14),
                                          gradient: const LinearGradient(
                                            colors: [Color(0xFF2A8A54), Color(0xFF46C97E)],
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFA6F060).withValues(alpha: 0.75),
                                            width: 1.1,
                                          ),
                                        ),
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(14),
                                            onTap: () => Navigator.pop(ctx, true),
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 14),
                                              child: Center(
                                                child: Text(
                                                  state.t('Logout', 'లాగ్ అవుట్'),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 15.5,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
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
                                              color: Colors.white.withValues(alpha: 0.25),
                                            ),
                                            padding: const EdgeInsets.symmetric(vertical: 14),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(14),
                                            ),
                                          ),
                                          child: Text(
                                            state.t('Cancel', 'రద్దు'),
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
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
                    ),
                  ],
                ),
              ),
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
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final notifs = state.appNotifications;
    state.markNotificationsRead();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final currentNotifs = state.appNotifications;
          return Particles(
            type: ParticleType.leaves,
            count: 10,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(color: cs.outline, borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 50),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            state.t('Farm Alerts & Offers', 'తోట అలర్ట్స్ & ఆఫర్లు'),
                            style: tt.titleLarge,
                          ),
                        ),
                        if (currentNotifs.isNotEmpty) ...[
                          TextButton.icon(
                            onPressed: () async {
                              await state.markNotificationsRead();
                              setSheetState(() {});
                            },
                            icon: const Icon(Icons.done_all_rounded, size: 16),
                            label: Text(
                              state.t('Read All', 'అన్నీ చదివాను'),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              minimumSize: const Size(0, 32),
                            ),
                          ),
                          IconButton(
                            tooltip: state.t('Delete All', 'అన్నీ తొలగించు'),
                            onPressed: () async {
                              await state.clearAllNotifications();
                              setSheetState(() {});
                            },
                            icon: Icon(Icons.delete_sweep_rounded, size: 20, color: cs.error),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (currentNotifs.isNotEmpty)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(ctx).height * 0.45,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: currentNotifs.length,
                        separatorBuilder: (_, _) => const Divider(height: 8),
                        itemBuilder: (_, idx) {
                          final n = currentNotifs[idx];
                          final icon = switch (n.type) {
                            'price_drop' => Icons.trending_down_rounded,
                            'order' => Icons.local_shipping_rounded,
                            'general' => Icons.campaign_rounded,
                            _ => Icons.local_offer_rounded,
                          };
                          final badgeColor = switch (n.type) {
                            'price_drop' => const Color(0xFF2D8A56),
                            'order' => cs.primary,
                            'general' => cs.tertiary,
                            _ => cs.secondary,
                          };
                          return FadeSlideIn(
                            delay: Duration(milliseconds: 70 + (idx * 45).clamp(0, 220)),
                            child: Dismissible(
                              key: ValueKey('notif_${n.id}'),
                              direction: DismissDirection.horizontal,
                              movementDuration: const Duration(milliseconds: 260),
                              resizeDuration: const Duration(milliseconds: 240),
                              onDismissed: (_) async {
                                await state.deleteNotification(n.id);
                                if (ctx.mounted) setSheetState(() {});
                              },
                              background: Container(
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [cs.error, cs.error.withValues(alpha: 0.7)],
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.delete_sweep_rounded, color: Colors.white),
                              ),
                              secondaryBackground: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [cs.error.withValues(alpha: 0.7), cs.error],
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.delete_sweep_rounded, color: Colors.white),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [Color(0xFF115426), Color(0xFF0A3C19), Color(0xFF072A12)],
                                  ),
                                  border: Border.all(
                                    color: const Color(0xFF9EE83B).withValues(alpha: 0.45),
                                  ),
                                ),
                                padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.asset(
                                        'assets/images/logo.jpg',
                                        width: 36,
                                        height: 36,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => CircleAvatar(
                                          backgroundColor: badgeColor.withValues(alpha: 0.25),
                                          child: Icon(icon, color: const Color(0xFF9EE83B), size: 20),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            n.title,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Container(
                                            height: 2,
                                            width: 44,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(4),
                                              gradient: const LinearGradient(
                                                colors: [Color(0xFF9EE83B), Color(0xFFFDE047)],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            n.message,
                                            style: const TextStyle(
                                              color: Color(0xFFEAF7EB),
                                              fontSize: 12.5,
                                              height: 1.32,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFE8F6B2),
                                                  borderRadius: BorderRadius.circular(12),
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
                                              const SizedBox(width: 6),
                                              const Flexible(
                                                child: Text(
                                                  'Freshness You Can Trust! 🥥',
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: Color(0xFFD5F5D8),
                                                    fontSize: 10,
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: state.t('Delete', 'తొలగించు'),
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () async {
                                        await state.deleteNotification(n.id);
                                        if (ctx.mounted) setSheetState(() {});
                                      },
                                      icon: const Icon(Icons.close_rounded, size: 18, color: Colors.white70),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  else ...[
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 110),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: cs.primary.withValues(alpha: 0.12),
                          child: Icon(Icons.wb_sunny_rounded, color: cs.primary),
                        ),
                        title: Text(state.t('5:30 AM Harvest Ready', 'ఉదయం 5:30 తాజా పంట సిద్ధం')),
                        subtitle: Text(state.t('Fresh tender coconuts & cold-pressed oil in stock today.', 'నేడు తాజా బొండాలు & గానుగ నూనె అందుబాటులో ఉన్నాయి.')),
                      ),
                    ),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 170),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: cs.secondary.withValues(alpha: 0.12),
                          child: Icon(Icons.local_offer_rounded, color: cs.secondary),
                        ),
                        title: Text(state.t('Use code GODAVARI10', 'GODAVARI10 కోడ్ వాడండి')),
                        subtitle: Text(state.t('Get 10% off in your Harvest Bag & Morning Plans.', 'మీ బ్యాగ్ & ఉదయం ప్లాన్‌పై 10% తగ్గింపు పొందండి.')),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _catTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: BouncyTap(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outline),
          ),
          child: Column(
            children: [
              Icon(icon, color: cs.primary, size: 24),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, height: 1.2),
              ),
            ],
          ),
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF3FAF3), Color(0xFFE5F4E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD0E8D0)),
        boxShadow: [
          BoxShadow(
            color: _forest.withValues(alpha: 0.08),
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
                          color: _limePill,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          team.purlySubtitle,
                          style: const TextStyle(
                            color: _forest,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.9,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'App Contributors',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: _forestDeep,
                        ),
                      ),
                      Text(
                        team.purlyTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: Color(0xFF475569)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.open_in_new_rounded, size: 18, color: _forest),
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
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: highlight ? const Color(0xFF65A30D) : const Color(0xFFD5E9D5),
              width: highlight ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: const Color(0xFFE0F2E0),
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
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: _forest,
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
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: _forestDeep,
                        height: 1.1,
                      ),
                    ),
                    if (role.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: highlight ? const Color(0xFFD9F2B4) : const Color(0xFFECF7EC),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 8.8,
                            fontWeight: FontWeight.w800,
                            color: _forest,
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
