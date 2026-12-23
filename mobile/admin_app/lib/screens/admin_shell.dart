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
  final IconData icon;

  const _NavItem(this.section, this.label, this.icon);
}

const List<_NavItem> _navItems = [
  _NavItem(AdminSection.dashboard, 'Dashboard', Icons.dashboard_rounded),
  _NavItem(AdminSection.orders, 'Orders', Icons.shopping_bag_rounded),
  _NavItem(AdminSection.products, 'Products', Icons.inventory_2_rounded),
  _NavItem(AdminSection.pricing, 'Pricing', Icons.currency_rupee_rounded),
  _NavItem(AdminSection.inventory, 'Inventory', Icons.warehouse_rounded),
  _NavItem(AdminSection.customers, 'Customers', Icons.people_rounded),
  _NavItem(AdminSection.delivery, 'Delivery Zones', Icons.local_shipping_rounded),
  _NavItem(AdminSection.marketing, 'Marketing', Icons.campaign_rounded),
  _NavItem(AdminSection.notifications, 'Notifications & Alerts', Icons.notifications_active_rounded),
  _NavItem(AdminSection.festivals, 'Festivals & Banners', Icons.auto_awesome_rounded),
  _NavItem(AdminSection.gallery, 'Gallery', Icons.photo_library_rounded),
  _NavItem(AdminSection.invoices, 'Invoices & Bills', Icons.receipt_long_rounded),
  _NavItem(AdminSection.payments, 'UPI Payments', Icons.qr_code_2_rounded),
  _NavItem(AdminSection.reports, 'Reports & Finance', Icons.assessment_rounded),
  _NavItem(AdminSection.analytics, 'Analytics', Icons.bar_chart_rounded),
  _NavItem(AdminSection.content, 'Site & Content', Icons.tune_rounded),
  _NavItem(AdminSection.inquiries, 'Enquiries & Support', Icons.forum_rounded),
  _NavItem(AdminSection.maintenance, 'Maintenance & Timings', Icons.build_rounded),
  _NavItem(AdminSection.security, 'Admin Security', Icons.verified_user_rounded),
];

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  String _titleFor(AdminSection s) {
    return _navItems.firstWhere((e) => e.section == s).label;
  }

  Widget _buildBody(AdminSection s) {
    switch (s) {
      case AdminSection.dashboard:
        return const DashboardScreen();
      case AdminSection.orders:
        return const OrdersScreen();
      case AdminSection.products:
        return const ProductsScreen();
      case AdminSection.pricing:
        return const PricingScreen();
      case AdminSection.inventory:
        return const InventoryScreen();
      case AdminSection.customers:
        return const CustomersScreen();
      case AdminSection.delivery:
        return const DeliveryScreen();
      case AdminSection.marketing:
        return const MarketingScreen();
      case AdminSection.notifications:
        return const NotificationsScreen();
      case AdminSection.festivals:
        return const FestivalsScreen();
      case AdminSection.gallery:
        return const GalleryScreen();
      case AdminSection.invoices:
        return const InvoicesScreen();
      case AdminSection.payments:
        return const PaymentsScreen();
      case AdminSection.reports:
        return const ReportsScreen();
      case AdminSection.analytics:
        return const AnalyticsScreen();
      case AdminSection.content:
        return const ContentScreen();
      case AdminSection.inquiries:
        return const InquiriesScreen();
      case AdminSection.maintenance:
        return const MaintenanceScreen();
      case AdminSection.security:
        return const SecurityScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AdminStateScope.of(context);
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: AdminColors.bg,
      drawer: isWide
          ? null
          : Drawer(
              backgroundColor: AdminColors.sidebar,
              child: _SidebarContent(
                onSelect: (s) {
                  state.selectSection(s);
                  Navigator.of(context).pop();
                },
              ),
            ),
      appBar: isWide
          ? null
          : AppBar(
              title: Text(_titleFor(state.activeSection)),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: AdminColors.border),
              ),
            ),
      body: Row(
        children: [
          if (isWide)
            Container(
              width: 260,
              decoration: const BoxDecoration(
                color: AdminColors.sidebar,
                border: Border(right: BorderSide(color: AdminColors.border)),
              ),
              child: _SidebarContent(
                onSelect: state.selectSection,
              ),
            ),
          Expanded(
            child: Column(
              children: [
                if (isWide)
                  Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: const BoxDecoration(
                      color: AdminColors.sidebar,
                      border: Border(bottom: BorderSide(color: AdminColors.border)),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _titleFor(state.activeSection),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        Text(
                          state.api.baseUrl,
                          style: const TextStyle(fontSize: 12, color: AdminColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                Expanded(child: _buildBody(state.activeSection)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarContent extends StatelessWidget {
  final ValueChanged<AdminSection> onSelect;

  const _SidebarContent({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final state = AdminStateScope.of(context);
    return SafeArea(
      child: Column(
        children: [
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AdminColors.border)),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AdminColors.emeraldSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AdminColors.emerald.withValues(alpha: 0.35)),
                  ),
                  child: const Icon(Icons.park_rounded, color: AdminColors.emeraldLight, size: 20),
                ),
                const SizedBox(width: 10),
                const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'KSR ADMIN',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 0.6),
                    ),
                    Text(
                      'MongoDB Panel',
                      style: TextStyle(fontSize: 10, color: AdminColors.emeraldLight),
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
                        color: active ? AdminColors.emerald.withValues(alpha: 0.3) : Colors.transparent,
                      ),
                    ),
                    tileColor: active ? AdminColors.emeraldSoft : Colors.transparent,
                    leading: Icon(
                      item.icon,
                      size: 19,
                      color: active ? AdminColors.emeraldLight : AdminColors.textSecondary,
                    ),
                    title: Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? AdminColors.emeraldLight : AdminColors.textSecondary,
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
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AdminColors.border)),
            ),
            child: Column(
              children: [
                ListTile(
                  dense: true,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  leading: const Icon(Icons.open_in_new_rounded, size: 17, color: AdminColors.textSecondary),
                  title: const Text('View Live Storefront', style: TextStyle(fontSize: 12, color: AdminColors.textSecondary)),
                  onTap: () => launchUrl(
                    Uri.parse('https://www.ksrcoconuts.online'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AdminColors.subtleBorder),
                  ),
                  child: Text(
                    state.adminEmail.isEmpty ? 'admin' : '${state.adminEmail} (${state.adminRole})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary),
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
