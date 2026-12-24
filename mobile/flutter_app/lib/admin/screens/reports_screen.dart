import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _period = 'monthly';
  Map<String, dynamic>? _data;
  bool _loading = true;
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
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/reports', query: {'period': _period});
      if (mounted) setState(() => _data = res);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = (_data?['orderSummary'] as Map<String, dynamic>?) ?? {};
    final payments = (_data?['paymentSummary'] as Map<String, dynamic>?) ?? {};
    final perf = (_data?['productPerformance'] as List?) ?? [];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: ['daily', 'weekly', 'monthly'].map((p) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(p.toUpperCase()),
                  selected: _period == p,
                  onSelected: (_) {
                    setState(() => _period = p);
                    _load();
                  },
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: _loading
              ? const AdminLoadingView(label: 'Generating financial report...')
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_error != null) AdminErrorBanner(message: _error!, onRetry: _load),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.45,
                        children: [
                          AdminStatCard(
                            label: 'Order Revenue',
                            value: formatCurrency(orders['revenue']),
                            subtitle: '${orders['total'] ?? 0} orders (${orders['completed'] ?? 0} done)',
                            icon: Icons.shopping_bag_rounded,
                          ),
                          AdminStatCard(
                            label: 'Verified UPI Revenue',
                            value: formatCurrency(payments['verifiedRevenue']),
                            subtitle: '${payments['verifiedCount'] ?? 0} verified',
                            icon: Icons.qr_code_2_rounded,
                            color: AdminColors.info,
                          ),
                          AdminStatCard(
                            label: 'Invoiced Total',
                            value: formatCurrency(_data?['invoiceTotal']),
                            subtitle: '${_data?['invoiceCount'] ?? 0} invoices',
                            icon: Icons.receipt_long_rounded,
                            color: AdminColors.emeraldLight,
                          ),
                          AdminStatCard(
                            label: 'Refunds / Cancelled',
                            value: formatCurrency(orders['refundedAmount']),
                            subtitle: '${orders['cancelled'] ?? 0} cancelled',
                            icon: Icons.assignment_return_rounded,
                            color: AdminColors.warning,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text('Product Performance', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      if (perf.isEmpty)
                        const AdminCard(child: Text('No product sales in this period.', style: TextStyle(color: AdminColors.textSecondary)))
                      else
                        AdminCard(
                          child: Column(
                            children: perf.map((item) {
                              final m = item as Map<String, dynamic>;
                              return ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text((m['name'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                subtitle: Text('${m['qty'] ?? 0} units sold', style: const TextStyle(fontSize: 11, color: AdminColors.textMuted)),
                                trailing: Text(formatCurrency(m['revenue']), style: const TextStyle(fontWeight: FontWeight.w700, color: AdminColors.emeraldLight)),
                              );
                            }).toList(),
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
