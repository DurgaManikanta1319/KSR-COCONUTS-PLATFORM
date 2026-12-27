import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/festival_banner_popup.dart';
import '../widgets/ksr_buddy.dart';
import '../widgets/launch_countdown_popup.dart';
import '../widgets/purly_edit_popup.dart';
import '../widgets/scheduled_banner_overlay.dart';
import '../widgets/shared_widgets.dart';
import 'catalog_screen.dart';
import 'cart_screen.dart';
import 'farm_screen.dart';
import 'help_center_screen.dart';
import 'home_screen.dart';
import 'orders_screen.dart';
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
  static const _shortcutsChannel = MethodChannel('com.ksrcoconuts.app/shortcuts');

  @override
  void initState() {
    super.initState();
    _initLauncherShortcuts();
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeShowFestivalPopup();
    });
  }

  Future<void> _initLauncherShortcuts() async {
    _shortcutsChannel.setMethodCallHandler((call) async {
      if (call.method == 'onShortcut' && call.arguments is String) {
        _handleShortcutAction(call.arguments as String);
      }
    });
    try {
      final initial = await _shortcutsChannel.invokeMethod<String>('getInitialShortcut');
      if (initial != null && initial.isNotEmpty && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _handleShortcutAction(initial);
        });
      }
    } catch (_) {}
  }

  void _handleShortcutAction(String action) {
    final state = AppStateScope.of(context);
    if (action == 'com.ksrcoconuts.app.SHORTCUT_MARKET') {
      state.setTab(1);
    } else if (action == 'com.ksrcoconuts.app.SHORTCUT_BAG') {
      state.setTab(2);
    } else if (action == 'com.ksrcoconuts.app.SHORTCUT_ORDERS') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const OrdersScreen()),
      );
    } else if (action == 'com.ksrcoconuts.app.SHORTCUT_HELP') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const HelpCenterScreen()),
      );
    }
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
      final customerDisplay = state.customerName.isNotEmpty
          ? state.customerName
          : state.t('Friend', 'మిత్రమా');
      final resolvedMessage = pendingNotif.message
          .replaceAll('{customer_name}', customerDisplay);
      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Notification',
        barrierColor: Colors.black.withValues(alpha: 0.65),
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (ctx, _, _) {
          return Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFF81C784), width: 1.8),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E676).withValues(alpha: 0.35),
                      blurRadius: 28,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    // Bottom-left Coconut Buddy visual
                    Positioned(
                      left: 10,
                      bottom: 8,
                      child: Opacity(
                        opacity: 0.94,
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/coconut_buddy.png',
                            width: 68,
                            height: 68,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD9F99D),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const KsrBuddySvg(
                                  KsrBuddyIcon.notification,
                                  size: 32,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pendingNotif.title,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF0B3B13),
                                      ),
                                    ),
                                    Container(
                                      width: 96,
                                      height: 2.5,
                                      margin: const EdgeInsets.only(top: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2E9E40),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () {
                                  state.markNotificationsRead();
                                  Navigator.pop(ctx);
                                },
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F5E9),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: const Color(0xFF81C784)),
                                  ),
                                  child: const Icon(Icons.close_rounded, size: 17, color: Color(0xFF0B3B13)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            resolvedMessage,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.45,
                              color: Color(0xFF1F4D27),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Align(
                            alignment: Alignment.centerRight,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () {
                                state.markNotificationsRead();
                                Navigator.pop(ctx);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF2E8B3D), Color(0xFF0E4A1A)],
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF155E22).withValues(alpha: 0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                                    SizedBox(width: 7),
                                    Text(
                                      'Got it',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w900,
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

      const lime = Color(0xFFA7F45D);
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
                    stops: const [0.0, 0.28, 0.72, 1.0],
                    colors: [
                      const Color(0xFF062812).withValues(alpha: 0.45),
                      const Color(0xFF072E14).withValues(alpha: 0.88),
                      const Color(0xFF062711).withValues(alpha: 0.94),
                      const Color(0xFF041A0B).withValues(alpha: 0.98),
                    ],
                  ),
                ),
              ),
            ),
            Particles(
              type: ParticleType.leaves,
              count: 12,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                  child: Column(
                    children: [
                      // Top bar with Refresh & optional Dismiss
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          PressScale(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: state.isLoading ? null : state.refreshSiteData,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: lime.withValues(alpha: 0.55)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.refresh_rounded, size: 16, color: lime),
                                    const SizedBox(width: 6),
                                    Text(
                                      state.isLoading ? '...' : state.t('Refresh', 'రీఫ్రెష్'),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (maint.maintenanceAllowDismiss) ...[
                            const SizedBox(width: 8),
                            PressScale(
                              child: IconButton.filledTonal(
                                onPressed: () => setState(() => _maintenanceDismissed = true),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black.withValues(alpha: 0.35),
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
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.topCenter,
                          children: [
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(top: 52),
                              padding: const EdgeInsets.fromLTRB(20, 62, 20, 20),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [Color(0xFF104E24), Color(0xFF0A3718), Color(0xFF062510)],
                                ),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: lime.withValues(alpha: 0.72),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: lime.withValues(alpha: 0.18),
                                    blurRadius: 24,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE5A952).withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: const Color(0xFFE5A952).withValues(alpha: 0.75),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.build_rounded,
                                          size: 13,
                                          color: Color(0xFFFACC15),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          state.t('MAINTENANCE MODE', 'నిర్వహణ మోడ్'),
                                          style: const TextStyle(
                                            color: Color(0xFFFDE047),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1.1,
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
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    displayMsg,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFFEAF7EB),
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      KsrBuddyAvatar(
                                        role: KsrBuddyRole.farm,
                                        mood: KsrBuddyMood.idle,
                                        size: 62,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        'Zzz... 😴',
                                        style: TextStyle(
                                          color: Color(0xFFD9F2B4),
                                          fontSize: 15,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  PressScale(
                                    child: KsrShimmerSweep(
                                      borderRadius: BorderRadius.circular(999),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(999),
                                        onTap: () => ApiService.openWhatsApp(
                                          maint.whatsappPhone,
                                          '${maint.whatsappGreeting}\nHi, I have an order while the app is under maintenance.',
                                        ),
                                        child: Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [Color(0xFF2E9E40), Color(0xFF65A30D)],
                                            ),
                                            borderRadius: BorderRadius.circular(999),
                                            border: Border.all(color: lime.withValues(alpha: 0.75)),
                                            boxShadow: [
                                              BoxShadow(
                                                color: lime.withValues(alpha: 0.25),
                                                blurRadius: 14,
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.chat_rounded, color: Colors.white, size: 19),
                                              const SizedBox(width: 8),
                                              Text(
                                                state.t('Order on WhatsApp', 'వాట్సాప్‌లో ఆర్డర్ చేయండి'),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 19),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: double.infinity,
                                    child: PressScale(
                                      child: OutlinedButton.icon(
                                        onPressed: () => ApiService.callPhone('+${maint.whatsappPhone}'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: BorderSide(color: lime.withValues(alpha: 0.55)),
                                          padding: const EdgeInsets.symmetric(vertical: 13),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(999),
                                          ),
                                        ),
                                        icon: const Icon(Icons.call_rounded, size: 17),
                                        label: Text(
                                          '${state.t('Call', 'కాల్ చేయండి')} +${maint.whatsappPhone}',
                                          style: const TextStyle(fontWeight: FontWeight.w800),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Overlapping Glowing KSR Logo
                            Container(
                              width: 104,
                              height: 104,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(color: Colors.white, width: 2.2),
                                boxShadow: [
                                  BoxShadow(
                                    color: lime.withValues(alpha: 0.55),
                                    blurRadius: 24,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(
                                'assets/images/logo.jpg',
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    Image.asset('assets/images/app_icon.png', fit: BoxFit.cover),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(width: 28, height: 1, color: Colors.white.withValues(alpha: 0.28)),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'KSR Coconuts™ • Ethakota, East Godavari',
                              style: TextStyle(
                                color: Color(0xFFD5F5D8),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(width: 28, height: 1, color: Colors.white.withValues(alpha: 0.28)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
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
                            const KsrBuddySvg(KsrBuddyIcon.bag, size: 24),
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
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Container(
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          decoration: BoxDecoration(
            color: state.isDark
                ? const Color(0xFF0A472D)
                : const Color(0xFFE6F7EA),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: const Color(0xFF35C978),
              width: 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF35C978).withValues(alpha: 0.45),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: (state.isDark
                        ? const Color(0xFFDFFF00)
                        : const Color(0xFFE8FF70))
                    .withValues(alpha: 0.25),
                blurRadius: 20,
              ),
            ],
          ),
          child: Row(
            children: [
              for (final item in [
                (0, Icons.explore_outlined, Icons.explore_rounded, state.t('Discover', 'హోమ్'), 0),
                (1, Icons.storefront_outlined, Icons.storefront_rounded, state.t('Market', 'మార్కెట్'), 0),
                (2, Icons.shopping_bag_outlined, Icons.shopping_bag_rounded, state.t('Bag', 'బ్యాగ్'), state.totalCartCount),
                (3, Icons.local_shipping_outlined, Icons.local_shipping_rounded, state.t('Bulk', 'బల్క్'), 0),
                (4, Icons.eco_outlined, Icons.eco_rounded, state.t('Farm', 'తోట'), 0),
                (5, Icons.groups_outlined, Icons.groups_rounded, state.t('Team', 'బృందం'), 0),
              ])
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => state.setTab(item.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
                      decoration: BoxDecoration(
                        gradient: state.tabIndex == item.$1
                            ? const LinearGradient(
                                colors: [Color(0xFF35C978), Color(0xFF073B25)],
                              )
                            : null,
                        border: state.tabIndex == item.$1
                            ? Border.all(
                                color: (state.isDark
                                        ? const Color(0xFFDFFF00)
                                        : const Color(0xFFE8FF70))
                                    .withValues(alpha: 0.85),
                                width: 1.1,
                              )
                            : null,
                        boxShadow: state.tabIndex == item.$1
                            ? [
                                BoxShadow(
                                  color: const Color(0xFF35C978)
                                      .withValues(alpha: 0.45),
                                  blurRadius: 10,
                                ),
                              ]
                            : null,
                        color: state.tabIndex == item.$1 ? null : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Badge(
                            isLabelVisible: item.$5 > 0,
                            label: Text('${item.$5}', style: const TextStyle(fontSize: 9)),
                            child: KsrBuddySvg(
                              switch (item.$1) {
                                0 => KsrBuddyIcon.home,
                                1 => KsrBuddyIcon.market,
                                2 => KsrBuddyIcon.bag,
                                3 => KsrBuddyIcon.bulk,
                                4 => KsrBuddyIcon.farm,
                                _ => KsrBuddyIcon.team,
                              },
                              size: 20,
                            ),
                          ),
                          const SizedBox(height: 1),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              item.$4,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: state.tabIndex == item.$1
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: state.tabIndex == item.$1
                                    ? Colors.white
                                    : cs.onSurface.withValues(alpha: 0.75),
                              ),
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
  }
}
