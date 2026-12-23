import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  bool _seeding = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/overview');
      if (mounted) setState(() => _data = res);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _seedDefaults() async {
    setState(() => _seeding = true);
    try {
      final res = await AdminStateScope.of(context).api.postJson('/api/admin/seed', {});
      final seeded = (res['seeded'] as Map<String, dynamic>?) ?? {};
      if (!mounted) return;
      if (seeded.isEmpty) {
        showAdminSnack(context, 'All collections already contain data.');
      } else {
        showAdminSnack(
          context,
          'Seeded: ${seeded.entries.map((e) => '${e.key} (${e.value})').join(', ')}',
        );
      }
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AdminStateScope.of(context);
    if (_loading && _data == null) {
      return const AdminLoadingView(label: 'Loading dashboard overview...');
    }

    final counts = (_data?['counts'] as Map<String, dynamic>?) ?? {};
    final sales = (_data?['salesOverview'] as Map<String, dynamic>?) ?? {};
    final lowStock = (_data?['lowStockProducts'] as List?) ?? [];
    final activities = (_data?['recentActivities'] as List?) ?? [];
    final mongoOk = _data?['mongoConfigured'] == true;

    return RefreshIndicator(
      onRefresh: _load,
      color: AdminColors.emerald,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_error != null) AdminErrorBanner(message: _error!, onRetry: _load),
          Row(
            children: [
              AdminBadge(
                label: mongoOk ? 'MongoDB Connected' : 'MongoDB Not Configured',
                color: mongoOk ? AdminColors.emeraldLight : AdminColors.warning,
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: _seeding ? null : _seedDefaults,
                icon: const Icon(Icons.download_rounded, size: 16),
                label: Text(_seeding ? 'Seeding...' : 'Seed Defaults'),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 900
                  ? 4
                  : constraints.maxWidth >= 560
                      ? 2
                      : 2;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: constraints.maxWidth >= 560 ? 1.45 : 1.15,
                children: [
                  AdminStatCard(
                    label: "Today's Revenue",
                    value: formatCurrency(sales['todayRevenue']),
                    subtitle: '${sales['todayOrders'] ?? 0} orders today',
                    icon: Icons.currency_rupee_rounded,
                    color: AdminColors.emeraldLight,
                    onTap: () => state.selectSection(AdminSection.reports),
                  ),
                  AdminStatCard(
                    label: 'Total Verified Revenue',
                    value: formatCurrency(sales['totalRevenue']),
                    subtitle: '${counts['completedOrders'] ?? 0} completed',
                    icon: Icons.trending_up_rounded,
                    color: AdminColors.info,
                    onTap: () => state.selectSection(AdminSection.analytics),
                  ),
                  AdminStatCard(
                    label: 'Pending Orders',
                    value: '${counts['pendingOrders'] ?? 0}',
                    subtitle: '${counts['pendingPayments'] ?? 0} UPI pending',
                    icon: Icons.shopping_bag_rounded,
                    color: AdminColors.warning,
                    onTap: () => state.selectSection(AdminSection.orders),
                  ),
                  AdminStatCard(
                    label: 'Low Stock Alerts',
                    value: '${counts['lowStockCount'] ?? 0}',
                    subtitle: '${counts['products'] ?? 0} total products',
                    icon: Icons.warning_amber_rounded,
                    color: (counts['lowStockCount'] ?? 0) > 0
                        ? AdminColors.danger
                        : AdminColors.emeraldLight,
                    onTap: () => state.selectSection(AdminSection.inventory),
                  ),
                  AdminStatCard(
                    label: 'New Enquiries',
                    value: '${counts['newInquiries'] ?? 0}',
                    subtitle: '${counts['inquiries'] ?? 0} total',
                    icon: Icons.forum_rounded,
                    color: AdminColors.info,
                    onTap: () => state.selectSection(AdminSection.inquiries),
                  ),
                  AdminStatCard(
                    label: 'Customers',
                    value: '${counts['totalCustomers'] ?? 0}',
                    subtitle: '${counts['invoices'] ?? 0} invoices',
                    icon: Icons.people_rounded,
                    color: AdminColors.emeraldLight,
                    onTap: () => state.selectSection(AdminSection.customers),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          const Text(
            'Quick Actions',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _QuickActionChip(
                icon: Icons.qr_code_2_rounded,
                label: 'Verify UPI (${counts['pendingPayments'] ?? 0})',
                onTap: () => state.selectSection(AdminSection.payments),
              ),
              _QuickActionChip(
                icon: Icons.receipt_long_rounded,
                label: 'Create Invoice',
                onTap: () => state.selectSection(AdminSection.invoices),
              ),
              _QuickActionChip(
                icon: Icons.notifications_active_rounded,
                label: 'Send Push Alert',
                onTap: () => state.selectSection(AdminSection.notifications),
              ),
              _QuickActionChip(
                icon: Icons.build_rounded,
                label: 'Maintenance & Timings',
                onTap: () => state.selectSection(AdminSection.maintenance),
              ),
              _QuickActionChip(
                icon: Icons.local_shipping_rounded,
                label: 'Delivery Zones (${counts['delivery'] ?? 0})',
                onTap: () => state.selectSection(AdminSection.delivery),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (lowStock.isNotEmpty) ...[
            const Text(
              'Low Stock Products',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            AdminCard(
              child: Column(
                children: lowStock.map((item) {
                  final m = item as Map<String, dynamic>;
                  final title = (m['title']?['en'] ?? m['slug'] ?? 'Product').toString();
                  final qty = m['stockQty'] ?? 0;
                  final threshold = m['lowStockThreshold'] ?? 0;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.inventory_2_outlined, color: AdminColors.warning),
                    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    subtitle: Text('Threshold: $threshold', style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary)),
                    trailing: AdminBadge(
                      label: '$qty left',
                      color: (qty as num) <= 0 ? AdminColors.danger : AdminColors.warning,
                    ),
                    onTap: () => state.selectSection(AdminSection.inventory),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
          ],
          const Text(
            'Recent Admin Activity',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          if (activities.isEmpty)
            const AdminCard(
              child: Text(
                'No recent activity logs yet.',
                style: TextStyle(color: AdminColors.textSecondary, fontSize: 13),
              ),
            )
          else
            AdminCard(
              child: Column(
                children: activities.map((act) {
                  final m = act as Map<String, dynamic>;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.history_rounded, color: AdminColors.emeraldLight, size: 18),
                    title: Text(
                      (m['summary'] ?? '${m['action']} ${m['resource']}').toString(),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      '${m['actorEmail'] ?? ''} • ${formatDate(m['createdAt'])}',
                      style: const TextStyle(fontSize: 11, color: AdminColors.textMuted),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 16, color: AdminColors.emeraldLight),
      label: Text(label),
      onPressed: onTap,
    );
  }
}
