import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  List<Map<String, dynamic>> _items = [];
  String _statusFilter = 'all';
  String _gatewayFilter = 'all';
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
      final res = await AdminStateScope.of(context).api.getJson(
        '/api/admin/payments',
        query: _statusFilter == 'all' ? null : {'status': _statusFilter},
      );
      if (mounted) setState(() => _items = ((res['items'] as List?) ?? []).cast<Map<String, dynamic>>());
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _setStatus(String id, String status) async {
    try {
      await AdminStateScope.of(context).api.patchJson('/api/admin/payments/$id', {'status': status});
      if (mounted) showAdminSnack(context, 'Payment marked $status.');
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), isError: true);
    }
  }

  Future<void> _syncCashfree(String cfOrderId) async {
    try {
      final res = await AdminStateScope.of(context).api.postJson(
        '/api/public/cashfree/verify',
        {'orderId': cfOrderId},
      );
      final paid = res['paid'] == true;
      if (mounted) {
        showAdminSnack(
          context,
          paid ? 'Cashfree confirmed PAID!' : 'Cashfree status: ${res['orderStatus'] ?? 'PENDING'}',
        );
      }
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _items.where((p) {
      final gw = (p['paymentGateway'] ?? 'upi_manual').toString();
      if (_gatewayFilter == 'cashfree') return gw == 'cashfree';
      if (_gatewayFilter == 'upi_manual') return gw != 'cashfree';
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final g in const [
                  ('all', 'ALL GATEWAYS'),
                  ('cashfree', 'CASHFREE LIVE'),
                  ('upi_manual', 'UPI QR'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(g.$2),
                      selected: _gatewayFilter == g.$1,
                      onSelected: (_) => setState(() => _gatewayFilter = g.$1),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['all', 'pending_verification', 'verified', 'rejected'].map((s) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(s.replaceAll('_', ' ').toUpperCase()),
                    selected: _statusFilter == s,
                    onSelected: (_) {
                      setState(() => _statusFilter = s);
                      _load();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        Expanded(
          child: _loading
              ? const AdminLoadingView(label: 'Loading payments...')
              : RefreshIndicator(
                  onRefresh: _load,
                  child: visible.isEmpty
                      ? ListView(
                          children: const [AdminEmptyState(icon: Icons.qr_code_2_rounded, title: 'No payments found')],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: visible.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, idx) {
                            final p = visible[idx];
                            final id = p['_id'].toString();
                            final st = (p['status'] ?? 'pending_verification').toString();
                            final isCf = p['paymentGateway'] == 'cashfree';
                            final cfOrderId = (p['gatewayOrderId'] ?? p['orderRef'] ?? '').toString();
                            return AdminCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_error != null && idx == 0)
                                    AdminErrorBanner(message: _error!, onRetry: _load),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${p['orderRef'] ?? ''} • ${p['customerName'] ?? 'Customer'}',
                                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                        ),
                                      ),
                                      AdminBadge(
                                        label: isCf ? 'CASHFREE' : 'UPI QR',
                                        color: isCf ? const Color(0xFF64B5F6) : AdminColors.emerald,
                                      ),
                                      const SizedBox(width: 6),
                                      AdminBadge(label: st.replaceAll('_', ' ').toUpperCase(), color: statusColor(st)),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${p['productName'] ?? ''} × ${p['quantity'] ?? 1} = ${formatCurrency(p['totalAmount'])}',
                                    style: const TextStyle(fontSize: 13, color: AdminColors.textSecondary),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${isCf ? 'CF ID: $cfOrderId' : 'UTR: ${p['utrNumber'] ?? '-'}'} • Phone: ${p['customerPhone'] ?? '-'} • ${formatDate(p['createdAt'])}',
                                    style: const TextStyle(fontSize: 11, color: AdminColors.textMuted),
                                  ),
                                  if (st == 'pending_verification' || isCf) ...[
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        if (isCf)
                                          OutlinedButton.icon(
                                            onPressed: () => _syncCashfree(cfOrderId),
                                            icon: const Icon(Icons.sync_rounded, size: 16),
                                            label: const Text('Sync Cashfree'),
                                          ),
                                        if (st == 'pending_verification') ...[
                                          ElevatedButton.icon(
                                            onPressed: () => _setStatus(id, 'verified'),
                                            icon: const Icon(Icons.check_rounded, size: 16),
                                            label: const Text('Verify'),
                                          ),
                                          OutlinedButton.icon(
                                            onPressed: () => _setStatus(id, 'rejected'),
                                            style: OutlinedButton.styleFrom(foregroundColor: AdminColors.danger),
                                            icon: const Icon(Icons.close_rounded, size: 16),
                                            label: const Text('Reject'),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                ),
        ),
      ],
    );
  }
}
