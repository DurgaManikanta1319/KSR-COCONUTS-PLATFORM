import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/purly_edit_popup.dart';
import '../widgets/shared_widgets.dart';
import 'catalog_screen.dart';
import 'cart_screen.dart';
import 'farm_screen.dart';
import 'home_screen.dart';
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

  @override
  void initState() {
    super.initState();
    if (widget.showAgencyPopup) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 450), () {
          if (!mounted) return;
          final phone = AppStateScope.of(context).siteData.settings.whatsappPhone;
          showPurlyEditPopup(context, whatsappPhone: phone);
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final maint = state.siteData.settings;

    if (maint.maintenanceEnabled && !_maintenanceDismissed) {
      return Scaffold(
        backgroundColor: const Color(0xFFF3F8EE),
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: Image.asset(
                  'assets/images/banners/maintenance_screen.jpg',
                  fit: BoxFit.contain,
                  width: double.infinity,
                ),
              ),
              // Transparent tap targets aligned over the WhatsApp CTA & Phone Pill
              Column(
                children: [
                  const Spacer(flex: 12),
                  GestureDetector(
                    onTap: () => ApiService.openWhatsApp(
                      maint.whatsappPhone,
                      '${maint.whatsappGreeting}\nHi, I have an order while the app is under maintenance.',
                    ),
                    child: Container(
                      height: 62,
                      margin: const EdgeInsets.symmetric(horizontal: 42),
                      color: Colors.transparent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => ApiService.callPhone('+${maint.whatsappPhone}'),
                    child: Container(
                      height: 44,
                      margin: const EdgeInsets.symmetric(horizontal: 64),
                      color: Colors.transparent,
                    ),
                  ),
                  const Spacer(flex: 4),
                ],
              ),
              Positioned(
                right: 14,
                bottom: 12,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: state.isLoading ? null : state.refreshSiteData,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: Text(state.isLoading ? '...' : state.t('Refresh', 'రీఫ్రెష్')),
                    ),
                    if (maint.maintenanceAllowDismiss) ...[
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        onPressed: () => setState(() => _maintenanceDismissed = true),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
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
    ];

    final showMiniCart =
        state.totalCartCount > 0 && (state.tabIndex == 0 || state.tabIndex == 1);

    return Scaffold(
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
        ],
      ),
    );
  }
}
