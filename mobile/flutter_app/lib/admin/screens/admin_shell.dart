import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import 'analytics_screen.dart';
import 'content_screen.dart';
import 'customers_screen.dart';
import 'dashboard_screen.dart';
import 'delivery_screen.dart';
import 'festivals_screen.dart';
import 'gallery_screen.dart';
import 'inquiries_screen.dart';
import 'inventory_screen.dart';
import 'invoices_screen.dart';
import 'maintenance_screen.dart';
import 'marketing_screen.dart';
import 'messages_screen.dart';
import 'notifications_screen.dart';
import 'orders_screen.dart';
import 'payments_screen.dart';
import 'pricing_screen.dart';
import 'products_screen.dart';
import 'reports_screen.dart';
import 'security_screen.dart';

class _NavItem {
  final AdminSection section;
  final String label;
  final String group;
  final IconData icon;

  const _NavItem(this.section, this.label, this.group, this.icon);
}

const List<_NavItem> _navItems = [
  _NavItem(AdminSection.dashboard, 'Dashboard', 'Core', Icons.dashboard_rounded),
  _NavItem(AdminSection.orders, 'Orders', 'Core', Icons.shopping_bag_rounded),
  _NavItem(AdminSection.products, 'Products', 'Catalog', Icons.inventory_2_rounded),
  _NavItem(AdminSection.pricing, 'Pricing', 'Catalog', Icons.currency_rupee_rounded),
  _NavItem(AdminSection.inventory, 'Inventory', 'Catalog', Icons.warehouse_rounded),
  _NavItem(AdminSection.customers, 'Customers', 'Operations', Icons.people_rounded),
  _NavItem(AdminSection.delivery, 'Delivery Zones', 'Operations', Icons.local_shipping_rounded),
  _NavItem(AdminSection.payments, 'UPI Payments', 'Finance', Icons.qr_code_2_rounded),
  _NavItem(AdminSection.invoices, 'Invoices & Bills', 'Finance', Icons.receipt_long_rounded),
  _NavItem(AdminSection.reports, 'Reports & Finance', 'Finance', Icons.assessment_rounded),
  _NavItem(AdminSection.analytics, 'Analytics', 'Growth', Icons.bar_chart_rounded),
  _NavItem(AdminSection.marketing, 'Marketing', 'Growth', Icons.campaign_rounded),
  _NavItem(AdminSection.messages, 'Message Library', 'Growth', Icons.chat_rounded),
  _NavItem(AdminSection.notifications, 'Notifications', 'Growth', Icons.notifications_active_rounded),
  _NavItem(AdminSection.festivals, 'Festivals & Banners', 'Content', Icons.auto_awesome_rounded),
  _NavItem(AdminSection.gallery, 'Gallery', 'Content', Icons.photo_library_rounded),
  _NavItem(AdminSection.content, 'Site & Content', 'Content', Icons.tune_rounded),
  _NavItem(AdminSection.inquiries, 'Enquiries', 'System', Icons.forum_rounded),
  _NavItem(AdminSection.maintenance, 'Maintenance', 'System', Icons.build_rounded),
  _NavItem(AdminSection.security, 'Security', 'System', Icons.verified_user_rounded),
];

class AdminShell extends StatefulWidget {
  final VoidCallback? onExitAdmin;

  const AdminShell({super.key, this.onExitAdmin});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  bool _hubOpen = false;

  String _titleFor(AdminSection s) {
    return _navItems.firstWhere((e) => e.section == s).label;
  }

  Future<void> _confirmLogout(BuildContext context, AdminState state) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out of Admin?'),
        content: Text(
          'Signed in as ${state.adminEmail.isEmpty ? 'admin' : state.adminEmail}. Do you want to sign out?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.logout_rounded, size: 17),
            label: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await state.logout();
    }
  }

  Widget _buildBody(AdminSection s) {
    switch (s) {
      case AdminSection.dashboard:
        return const DashboardScreen(key: ValueKey(AdminSection.dashboard));
      case AdminSection.orders:
        return const OrdersScreen(key: ValueKey(AdminSection.orders));
      case AdminSection.products:
        return const ProductsScreen(key: ValueKey(AdminSection.products));
      case AdminSection.pricing:
        return const PricingScreen(key: ValueKey(AdminSection.pricing));
      case AdminSection.inventory:
        return const InventoryScreen(key: ValueKey(AdminSection.inventory));
      case AdminSection.customers:
        return const CustomersScreen(key: ValueKey(AdminSection.customers));
      case AdminSection.delivery:
        return const DeliveryScreen(key: ValueKey(AdminSection.delivery));
      case AdminSection.marketing:
        return const MarketingScreen(key: ValueKey(AdminSection.marketing));
      case AdminSection.messages:
        return const MessagesScreen(key: ValueKey(AdminSection.messages));
      case AdminSection.notifications:
        return const NotificationsScreen(key: ValueKey(AdminSection.notifications));
      case AdminSection.festivals:
        return const FestivalsScreen(key: ValueKey(AdminSection.festivals));
      case AdminSection.gallery:
        return const GalleryScreen(key: ValueKey(AdminSection.gallery));
      case AdminSection.invoices:
        return const InvoicesScreen(key: ValueKey(AdminSection.invoices));
      case AdminSection.payments:
        return const PaymentsScreen(key: ValueKey(AdminSection.payments));
      case AdminSection.reports:
        return const ReportsScreen(key: ValueKey(AdminSection.reports));
      case AdminSection.analytics:
        return const AnalyticsScreen(key: ValueKey(AdminSection.analytics));
      case AdminSection.content:
        return const ContentScreen(key: ValueKey(AdminSection.content));
      case AdminSection.inquiries:
        return const InquiriesScreen(key: ValueKey(AdminSection.inquiries));
      case AdminSection.maintenance:
        return const MaintenanceScreen(key: ValueKey(AdminSection.maintenance));
      case AdminSection.security:
        return const SecurityScreen(key: ValueKey(AdminSection.security));
    }
  }

  void _openThemeAndLayoutSheet(BuildContext context) {
    final state = AdminStateScope.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => AnimatedBuilder(
        animation: state,
        builder: (ctx, _) {
          final cs = Theme.of(ctx).colorScheme;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: cs.onSurface.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Admin Theme & Layout Studio',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 14),
                    const Text('UI Theme', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AdminThemePreset.values.map((preset) {
                        final selected = state.themePreset == preset;
                        final p = AdminPalette.of(preset);
                        return ChoiceChip(
                          avatar: CircleAvatar(backgroundColor: p.primary, radius: 7),
                          label: Text(preset.label),
                          selected: selected,
                          onSelected: (_) => state.setThemePreset(preset),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    const Text('Security', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Fingerprint Lock for Admin', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      subtitle: const Text('Require fingerprint when opening Admin Panel', style: TextStyle(fontSize: 11)),
                      value: state.biometricEnabled,
                      onChanged: state.setBiometricEnabled,
                    ),
                    const SizedBox(height: 12),
                    const Text('Navigation Layout', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    ...AdminLayoutMode.values.map((mode) {
                      final selected = state.layoutMode == mode;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: selected ? cs.primary.withValues(alpha: 0.14) : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? cs.primary : cs.outline,
                          ),
                        ),
                        child: ListTile(
                          dense: true,
                          leading: Icon(
                            mode == AdminLayoutMode.hubGrid
                                ? Icons.grid_view_rounded
                                : mode == AdminLayoutMode.sidebarDrawer
                                    ? Icons.view_sidebar_rounded
                                    : Icons.dock_rounded,
                            color: selected ? cs.primary : null,
                          ),
                          title: Text(mode.label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                          subtitle: Text(mode.subtitle, style: const TextStyle(fontSize: 11)),
                          trailing: selected ? Icon(Icons.check_circle_rounded, color: cs.primary, size: 19) : null,
                          onTap: () {
                            state.setLayoutMode(mode);
                            setState(() => _hubOpen = false);
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openAllToolsSheet(BuildContext context) {
    final state = AdminStateScope.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        builder: (ctx, scrollCtrl) {
          final cs = Theme.of(ctx).colorScheme;
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: cs.onSurface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('All 19 Admin Tools', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Expanded(
                  child: GridView.builder(
                    controller: scrollCtrl,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.05,
                    ),
                    itemCount: _navItems.length,
                    itemBuilder: (_, idx) {
                      final item = _navItems[idx];
                      final active = state.activeSection == item.section;
                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          state.selectSection(item.section);
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: active ? cs.primary.withValues(alpha: 0.16) : cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: active ? cs.primary : cs.outline),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(item.icon, color: active ? cs.primary : cs.onSurface, size: 22),
                              const SizedBox(height: 6),
                              Text(
                                item.label,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                                  color: active ? cs.primary : cs.onSurface,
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
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AdminStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final palette = AdminPalette.of(state.themePreset);
    final isWide = MediaQuery.of(context).size.width >= 900;
    final useSidebar = state.layoutMode == AdminLayoutMode.sidebarDrawer;
    final useDock = state.layoutMode == AdminLayoutMode.compactDock;
    final useHub = state.layoutMode == AdminLayoutMode.hubGrid;

    final mainContent = AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) {
        return FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.03, 0),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        );
      },
      child: (useHub && _hubOpen)
          ? _HubGridLauncher(
              key: const ValueKey('hub_launcher'),
              active: state.activeSection,
              onSelect: (s) {
                state.selectSection(s);
                setState(() => _hubOpen = false);
              },
            )
          : _buildBody(state.activeSection),
    );

    const dockSections = [
      AdminSection.dashboard,
      AdminSection.orders,
      AdminSection.products,
      AdminSection.payments,
    ];

    return Scaffold(
      backgroundColor: palette.bg,
      drawer: (!isWide && useSidebar)
          ? Drawer(
              backgroundColor: palette.surface,
              child: _SidebarContent(
                onSelect: (s) {
                  state.selectSection(s);
                  Navigator.of(context).pop();
                },
                onExitAdmin: widget.onExitAdmin,
              ),
            )
          : null,
      appBar: isWide
          ? null
          : AppBar(
              leading: useSidebar
                  ? null
                  : (useHub
                      ? IconButton(
                          tooltip: _hubOpen ? 'Close Hub' : 'All Admin Tools',
                          onPressed: () => setState(() => _hubOpen = !_hubOpen),
                          icon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              _hubOpen ? Icons.close_rounded : Icons.grid_view_rounded,
                              key: ValueKey(_hubOpen),
                              color: cs.primary,
                            ),
                          ),
                        )
                      : IconButton(
                          tooltip: 'All Tools',
                          onPressed: () => _openAllToolsSheet(context),
                          icon: Icon(Icons.apps_rounded, color: cs.primary),
                        )),
              title: Text(_hubOpen && useHub ? 'Admin Command Hub' : _titleFor(state.activeSection)),
              actions: [
                IconButton(
                  onPressed: () => _openThemeAndLayoutSheet(context),
                  tooltip: 'Themes & Layouts',
                  icon: Icon(Icons.palette_outlined, color: cs.primary),
                ),
                if (widget.onExitAdmin != null)
                  IconButton(
                    onPressed: widget.onExitAdmin,
                    tooltip: 'Back to Storefront',
                    icon: const Icon(Icons.storefront_rounded),
                  ),
                IconButton(
                  onPressed: () => _confirmLogout(context, state),
                  tooltip: 'Sign Out of Admin',
                  icon: const Icon(Icons.logout_rounded, color: AdminColors.danger),
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: palette.border),
              ),
            ),
      bottomNavigationBar: (!isWide && useDock)
          ? NavigationBar(
              backgroundColor: palette.surface,
              indicatorColor: cs.primary.withValues(alpha: 0.2),
              selectedIndex: dockSections.contains(state.activeSection)
                  ? dockSections.indexOf(state.activeSection)
                  : 4,
              onDestinationSelected: (idx) {
                if (idx < 4) {
                  state.selectSection(dockSections[idx]);
                } else {
                  _openAllToolsSheet(context);
                }
              },
              destinations: const [
                NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
                NavigationDestination(icon: Icon(Icons.shopping_bag_rounded), label: 'Orders'),
                NavigationDestination(icon: Icon(Icons.inventory_2_rounded), label: 'Products'),
                NavigationDestination(icon: Icon(Icons.qr_code_2_rounded), label: 'UPI'),
                NavigationDestination(icon: Icon(Icons.apps_rounded), label: 'More'),
              ],
            )
          : null,
      body: Row(
        children: [
          if (isWide)
            Container(
              width: 260,
              decoration: BoxDecoration(
                color: palette.surface,
                border: Border(right: BorderSide(color: palette.border)),
              ),
              child: _SidebarContent(
                onSelect: state.selectSection,
                onExitAdmin: widget.onExitAdmin,
              ),
            ),
          Expanded(
            child: Column(
              children: [
                if (isWide)
                  Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      border: Border(bottom: BorderSide(color: palette.border)),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _titleFor(state.activeSection),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => _openThemeAndLayoutSheet(context),
                          tooltip: 'Themes & Layouts',
                          icon: Icon(Icons.palette_outlined, color: cs.primary),
                        ),
                        IconButton(
                          onPressed: () => _confirmLogout(context, state),
                          tooltip: 'Sign Out of Admin',
                          icon: const Icon(Icons.logout_rounded, color: AdminColors.danger),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          state.api.baseUrl,
                          style: TextStyle(fontSize: 12, color: palette.textSecondary),
                        ),
                      ],
                    ),
                  ),
                if (!isWide && useHub && !_hubOpen)
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: palette.surface,
                      border: Border(bottom: BorderSide(color: palette.border)),
                    ),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      itemCount: _navItems.length,
                      itemBuilder: (_, idx) {
                        final item = _navItems[idx];
                        final active = state.activeSection == item.section;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            avatar: Icon(item.icon, size: 15, color: active ? cs.primary : null),
                            label: Text(item.label, style: const TextStyle(fontSize: 11)),
                            selected: active,
                            onSelected: (_) => state.selectSection(item.section),
                          ),
                        );
                      },
                    ),
                  ),
                Expanded(child: mainContent),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HubGridLauncher extends StatelessWidget {
  final AdminSection active;
  final ValueChanged<AdminSection> onSelect;

  const _HubGridLauncher({
    super.key,
    required this.active,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.98,
      ),
      itemCount: _navItems.length,
      itemBuilder: (_, idx) {
        final item = _navItems[idx];
        final selected = item.section == active;
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 220 + (idx * 25).clamp(0, 350)),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) {
            return Opacity(
              opacity: t,
              child: Transform.scale(scale: 0.92 + (t * 0.08), child: child),
            );
          },
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => onSelect(item.section),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: selected ? cs.primary.withValues(alpha: 0.18) : cs.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? cs.primary : cs.outline,
                  width: selected ? 1.5 : 1,
                ),
                boxShadow: [
                  if (selected)
                    BoxShadow(
                      color: cs.primary.withValues(alpha: 0.2),
                      blurRadius: 16,
                    ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(item.icon, color: cs.primary, size: 22),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: selected ? cs.primary : cs.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SidebarContent extends StatelessWidget {
  final ValueChanged<AdminSection> onSelect;
  final VoidCallback? onExitAdmin;

  const _SidebarContent({required this.onSelect, this.onExitAdmin});

  @override
  Widget build(BuildContext context) {
    final state = AdminStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final palette = AdminPalette.of(state.themePreset);

    return SafeArea(
      child: Column(
        children: [
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: palette.border)),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cs.primary.withValues(alpha: 0.45)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.asset(
                      'assets/images/logo.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(Icons.admin_panel_settings_rounded, color: cs.primary, size: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'KSR ADMIN',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 0.6),
                    ),
                    Text(
                      state.themePreset.label,
                      style: TextStyle(fontSize: 10, color: cs.primary, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _navItems.length,
              itemBuilder: (context, idx) {
                final item = _navItems[idx];
                final active = state.activeSection == item.section;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: ListTile(
                    dense: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: active ? cs.primary.withValues(alpha: 0.35) : Colors.transparent,
                      ),
                    ),
                    tileColor: active ? cs.primary.withValues(alpha: 0.14) : Colors.transparent,
                    leading: Icon(
                      item.icon,
                      size: 19,
                      color: active ? cs.primary : palette.textSecondary,
                    ),
                    title: Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? cs.primary : palette.textSecondary,
                      ),
                    ),
                    onTap: () => onSelect(item.section),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: palette.border)),
            ),
            child: Column(
              children: [
                ListTile(
                  dense: true,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  leading: Icon(Icons.open_in_new_rounded, size: 17, color: palette.textSecondary),
                  title: Text('View Live Storefront', style: TextStyle(fontSize: 12, color: palette.textSecondary)),
                  onTap: () => launchUrl(
                    Uri.parse('https://www.ksrcoconuts.online'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                if (onExitAdmin != null)
                  ListTile(
                    dense: true,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    leading: Icon(Icons.arrow_back_rounded, size: 17, color: cs.primary),
                    title: Text('Back to Storefront App', style: TextStyle(fontSize: 12, color: cs.primary, fontWeight: FontWeight.w600)),
                    onTap: onExitAdmin,
                  ),
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: palette.inputBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: palette.subtleBorder),
                  ),
                  child: Text(
                    state.adminEmail.isEmpty ? 'admin' : '${state.adminEmail} (${state.adminRole})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: palette.textSecondary),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: state.logout,
                    style: TextButton.styleFrom(
                      foregroundColor: AdminColors.danger,
                      alignment: Alignment.centerLeft,
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
