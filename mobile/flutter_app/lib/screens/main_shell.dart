import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/festival_banner_popup.dart';
import '../widgets/launch_countdown_popup.dart';
import '../widgets/purly_edit_popup.dart';
import '../widgets/scheduled_banner_overlay.dart';
import '../widgets/shared_widgets.dart';
import 'catalog_screen.dart';
import 'cart_screen.dart';
import 'farm_screen.dart';
import 'home_screen.dart';
import 'team_screen.dart';
import 'wholesale_screen.dart';

class MainShell extends StatefulWidget {
  final bool showAgencyPopup;

  const MainShell({super.key, this.showAgencyPopup = true});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  String _catalogCategory = 'all';
  bool _maintenanceDismissed = false;
  bool _morningDismissed = false;
  DateTime? _lastBackPressed;
  bool _nightDismissed = false;
  final Set<String> _shownBannerIds = {};
  bool _countdownShownThisSession = false;
  bool _agencyPopupChecked = false;
  bool _popupActive = false;
  AppState? _listenedState;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeShowFestivalPopup();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppStateScope.of(context);
    if (_listenedState != state) {
      _listenedState?.removeListener(_onStateChanged);
      _listenedState = state;
      _listenedState?.addListener(_onStateChanged);
    }
  }

  void _onStateChanged() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeShowFestivalPopup();
    });
  }

  Future<void> _maybeShowFestivalPopup() async {
    if (!mounted || _popupActive) return;
    final state = AppStateScope.of(context);
    if (state.isLoading) return;
    if (state.siteData.settings.maintenanceEnabled && !_maintenanceDismissed) return;

    if (widget.showAgencyPopup && !_agencyPopupChecked) {
      _agencyPopupChecked = true;
      if (state.siteData.settings.purlyEditPopupEnabled) {
        await Future.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;
        _popupActive = true;
        await showPurlyEditPopup(
          context,
          whatsappPhone: state.siteData.settings.whatsappPhone,
        );
        _popupActive = false;
        if (!mounted) return;
      }
    }

    final countdown = state.siteData.settings.launchCountdown;
    if (countdown.enabled && !_countdownShownThisSession) {
      _countdownShownThisSession = true;
      _popupActive = true;
      await showLaunchCountdownPopup(context, countdown);
      _popupActive = false;
      if (!mounted) return;
    } else if (!countdown.enabled) {
      _countdownShownThisSession = false;
    }

    final pendingNotif = state.pendingPopupNotification;
    if (pendingNotif != null) {
      state.clearPendingPopupNotification();
      _popupActive = true;
      await showDialog<void>(
        context: context,
        builder: (ctx) {
          final cs = Theme.of(ctx).colorScheme;
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.notifications_active_rounded, color: cs.primary, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    pendingNotif.title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            content: Text(
              pendingNotif.message,
              style: const TextStyle(fontSize: 14, height: 1.45),
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  state.markNotificationsRead();
                  Navigator.pop(ctx);
                },
                child: const Text('Got it'),
              ),
            ],
          );
        },
      );
      _popupActive = false;
      if (!mounted) return;
    }

    final banners = state.siteData.festivalBanners;
    if (banners.isEmpty) return;

    final nextBanner = banners.where((b) => !_shownBannerIds.contains(b.id)).firstOrNull;
    if (nextBanner == null) return;

    _shownBannerIds.add(nextBanner.id);
    _popupActive = true;
    await showFestivalBannerPopup(context, nextBanner);
    _popupActive = false;
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _listenedState?.removeListener(_onStateChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final maint = state.siteData.settings;

    if (maint.maintenanceEnabled && !_maintenanceDismissed) {
      final tt = Theme.of(context).textTheme;
      final title = (state.isTelugu ? maint.maintenanceTitleTe : maint.maintenanceTitleEn).trim();
      final message = (state.isTelugu ? maint.maintenanceMessageTe : maint.maintenanceMessageEn).trim();
      final displayTitle = title.isNotEmpty
          ? title
          : state.t('We’re Upgrading Our Farm Store', 'మేము మా యాప్‌ను అప్‌డేట్ చేస్తున్నాము');
      final displayMsg = message.isNotEmpty
          ? message
          : state.t(
              'Our catalog is getting a fresh update. For urgent tender coconut or bulk orders, reach us directly on WhatsApp or call.',
              'తాజా కొబ్బరి ధరలు & స్టాక్ అప్‌డేట్ అవుతున్నాయి. అత్యవసర ఆర్డర్ల కోసం వాట్సాప్ లేదా కాల్ ద్వారా సంప్రదించండి.',
            );

      return Scaffold(
        backgroundColor: const Color(0xFF0A2117),
        body: Particles(
          type: ParticleType.leaves,
          count: 14,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0A2117),
                  Color(0xFF143D2B),
                  Color(0xFF1B4F37),
                  Color(0xFF0D281C),
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                child: Column(
                  children: [
                    // Top bar with Refresh & optional Dismiss
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        PressScale(
                          child: FilledButton.tonalIcon(
                            onPressed: state.isLoading ? null : state.refreshSiteData,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white.withValues(alpha: 0.12),
                              foregroundColor: const Color(0xFFA7F45D),
                            ),
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: Text(state.isLoading ? '...' : state.t('Refresh', 'రీఫ్రెష్')),
                          ),
                        ),
                        if (maint.maintenanceAllowDismiss) ...[
                          const SizedBox(width: 8),
                          PressScale(
                            child: IconButton.filledTonal(
                              onPressed: () => setState(() => _maintenanceDismissed = true),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white.withValues(alpha: 0.12),
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const Spacer(),
                    FadeSlideIn(
                      child: NeonBorderCard(
                        active: true,
                        borderRadius: 28,
                        backgroundColor: Colors.black.withValues(alpha: 0.34),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 96,
                              height: 96,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFA7F45D).withValues(alpha: 0.75),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF42B877).withValues(alpha: 0.35),
                                    blurRadius: 20,
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Container(
                                  color: Colors.white,
                                  child: Image.asset(
                                    'assets/images/logo.jpg',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5A952).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFE5A952).withValues(alpha: 0.55),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.engineering_rounded,
                                    size: 14,
                                    color: Color(0xFFE5A952),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    state.t('MAINTENANCE MODE', 'నిర్వహణ మోడ్'),
                                    style: const TextStyle(
                                      color: Color(0xFFE5A952),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              displayTitle,
                              textAlign: TextAlign.center,
                              style: tt.headlineMedium?.copyWith(
                                color: Colors.white,
                                fontSize: 21,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              displayMsg,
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
                              label: state.t('Order on WhatsApp', 'వాట్సాప్‌లో ఆర్డర్ చేయండి'),
                              onPressed: () => ApiService.openWhatsApp(
                                maint.whatsappPhone,
                                '${maint.whatsappGreeting}\nHi, I have an order while the app is under maintenance.',
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: PressScale(
                                child: OutlinedButton.icon(
                                  onPressed: () => ApiService.callPhone('+${maint.whatsappPhone}'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFFAF7F2),
                                    side: BorderSide(
                                      color: Colors.white.withValues(alpha: 0.25),
                                    ),
                                    padding: const EdgeInsets.symmetric(vertical: 13),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  icon: const Icon(Icons.call_rounded, size: 17),
                                  label: Text(
                                    '${state.t('Call', 'కాల్ చేయండి')} +${maint.whatsappPhone}',
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'KSR Coconuts™ • Ethakota, East Godavari',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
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

    final now = DateTime.now();
    if (maint.morningBanner.isActiveAt(now) && !_morningDismissed) {
      return ScheduledBannerOverlay(
        banner: maint.morningBanner,
        isNight: false,
        onDismiss: () => setState(() => _morningDismissed = true),
      );
    }
    if (maint.nightBanner.isActiveAt(now) && !_nightDismissed) {
      return ScheduledBannerOverlay(
        banner: maint.nightBanner,
        isNight: true,
        onDismiss: () => setState(() => _nightDismissed = true),
      );
    }

    final screens = [
      HomeScreen(
        onSelectCategory: (cat) {
          setState(() => _catalogCategory = cat);
          state.setTab(1);
        },
      ),
      CatalogScreen(initialCategory: _catalogCategory),
      const CartScreen(),
      const WholesaleScreen(),
      const FarmScreen(),
      const TeamScreen(),
    ];

    final showMiniCart =
        state.totalCartCount > 0 && (state.tabIndex == 0 || state.tabIndex == 1);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (state.goBackOrHome()) return;
        final now = DateTime.now();
        if (_lastBackPressed != null &&
            now.difference(_lastBackPressed!) < const Duration(seconds: 2)) {
          SystemNavigator.pop();
          return;
        }
        _lastBackPressed = now;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 2),
            content: Text(
              state.t(
                'Press back again to exit KSR Coconuts™',
                'యాప్ నుండి నిష్క్రమించడానికి మళ్లీ బ్యాక్ నొక్కండి',
              ),
            ),
          ),
        );
      },
      child: Scaffold(
      body: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, anim) {
              return FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.02, 0),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey(state.tabIndex),
              child: screens[state.tabIndex],
            ),
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: 10,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              transitionBuilder: (child, anim) => SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutBack)),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: showMiniCart
                  ? BouncyTap(
                      key: const ValueKey('mini-cart'),
                      onTap: () => state.setTab(2),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: cs.primary,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: cs.primary.withValues(alpha: 0.32),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.shopping_bag_rounded, color: cs.onPrimary, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Row(
                                children: [
                                  Text(
                                    '${state.totalCartCount} ${state.totalCartCount == 1 ? state.t('item', 'ఐటమ్') : state.t('items', 'ఐటమ్స్')} • ',
                                    style: TextStyle(
                                      color: cs.onPrimary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  AnimatedRupeeText(
                                    amount: state.grandTotal,
                                    style: TextStyle(
                                      color: cs.onPrimary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${state.t('View Bag', 'బ్యాగ్ చూడండి')} →',
                              style: TextStyle(
                                color: cs.onPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('empty-mini-cart')),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.tabIndex,
        onDestinationSelected: state.setTab,
        backgroundColor: cs.surface,
        indicatorColor: cs.primary.withValues(alpha: 0.14),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded, color: cs.primary),
            label: state.t('Discover', 'హోమ్'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded, color: cs.primary),
            label: state.t('Market', 'మార్కెట్'),
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: state.totalCartCount > 0,
              label: Text('${state.totalCartCount}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: state.totalCartCount > 0,
              label: Text('${state.totalCartCount}'),
              child: Icon(Icons.shopping_bag_rounded, color: cs.primary),
            ),
            label: state.t('Bag', 'బ్యాగ్'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.local_shipping_outlined),
            selectedIcon: Icon(Icons.local_shipping_rounded, color: cs.primary),
            label: state.t('Bulk', 'బల్క్'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.eco_outlined),
            selectedIcon: Icon(Icons.eco_rounded, color: cs.primary),
            label: state.t('Farm', 'తోట'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded, color: cs.primary),
            label: state.t('Team', 'బృందం'),
          ),
        ],
      ),
    ),
    );
  }
}
