import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class MarketingScreen extends StatefulWidget {
  const MarketingScreen({super.key});

  @override
  State<MarketingScreen> createState() => _MarketingScreenState();
}

class _MarketingScreenState extends State<MarketingScreen> {
  List<Map<String, dynamic>> _coupons = [];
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
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/coupons');
      if (mounted) {
        setState(() => _coupons = ((res['items'] as List?) ?? []).cast<Map<String, dynamic>>());
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openCouponEditor([Map<String, dynamic>? existing]) async {
    final isEdit = existing != null;
    final codeCtrl = TextEditingController(text: (existing?['code'] ?? '').toString());
    final titleCtrl = TextEditingController(text: (existing?['title'] ?? '').toString());
    String discountType = (existing?['discountType'] ?? 'percent').toString();
    final valCtrl = TextEditingController(text: (existing?['discountValue'] ?? 10).toString());
    final minCtrl = TextEditingController(text: (existing?['minOrderValue'] ?? 200).toString());
    final maxCtrl = TextEditingController(text: (existing?['maxDiscount'] ?? 100).toString());
    final expCtrl = TextEditingController(text: (existing?['expiresAt'] ?? '').toString());

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(isEdit ? 'Edit Promo Coupon' : 'Create Promo Coupon'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: codeCtrl, enabled: !isEdit, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'Coupon Code * (e.g. KSR10)')),
                const SizedBox(height: 10),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title * (e.g. 10% Off First Order)')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: ['percent', 'flat'].contains(discountType) ? discountType : 'percent',
                  decoration: const InputDecoration(labelText: 'Discount Type'),
                  items: const [
                    DropdownMenuItem(value: 'percent', child: Text('Percentage (%)')),
                    DropdownMenuItem(value: 'flat', child: Text('Flat (₹)')),
                  ],
                  onChanged: (v) => setLocal(() => discountType = v ?? 'percent'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: TextField(controller: valCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Value *'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: minCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Min Order ₹'))),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: TextField(controller: maxCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Max Discount ₹'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: expCtrl, decoration: const InputDecoration(labelText: 'Expires (YYYY-MM-DD)'))),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (codeCtrl.text.trim().isEmpty || titleCtrl.text.trim().isEmpty) return;
                final payload = {
                  'code': codeCtrl.text.trim().toUpperCase(),
                  'title': titleCtrl.text.trim(),
                  'discountType': discountType,
                  'discountValue': double.tryParse(valCtrl.text.trim()) ?? 0,
                  'minOrderValue': double.tryParse(minCtrl.text.trim()) ?? 0,
                  'maxDiscount': double.tryParse(maxCtrl.text.trim()) ?? 0,
                  'expiresAt': expCtrl.text.trim(),
                  'isActive': existing?['isActive'] ?? true,
                };
                try {
                  final api = AdminStateScope.of(context).api;
                  if (isEdit) {
                    await api.patchJson('/api/admin/coupons/${existing['_id']}', payload);
                  } else {
                    await api.postJson('/api/admin/coupons', payload);
                  }
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } catch (e) {
                  if (ctx.mounted) showAdminSnack(ctx, e.toString(), isError: true);
                }
              },
              child: Text(isEdit ? 'Save' : 'Create'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      if (mounted) showAdminSnack(context, isEdit ? 'Coupon updated.' : 'Coupon created.');
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AdminColors.emerald,
        foregroundColor: const Color(0xFF042217),
        onPressed: () => _openCouponEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Coupon', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: _loading
          ? const AdminLoadingView(label: 'Loading coupons...')
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null) AdminErrorBanner(message: _error!, onRetry: _load),
                  if (_coupons.isEmpty)
                    const AdminEmptyState(icon: Icons.campaign_outlined, title: 'No promo coupons yet')
                  else
                    ..._coupons.map((c) {
                      final id = c['_id'].toString();
                      final active = c['isActive'] == true;
                      final isPercent = c['discountType'] == 'percent';
                      final valLabel = isPercent ? '${c['discountValue']}% OFF' : '${formatCurrency(c['discountValue'])} OFF';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AdminCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          (c['code'] ?? '').toString(),
                                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AdminColors.emeraldLight),
                                        ),
                                        const SizedBox(width: 8),
                                        AdminBadge(label: valLabel, color: AdminColors.info),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text((c['title'] ?? '').toString(), style: const TextStyle(fontSize: 13)),
                                    Text(
                                      'Min order: ${formatCurrency(c['minOrderValue'])} • Used: ${c['usedCount'] ?? 0}',
                                      style: const TextStyle(fontSize: 11, color: AdminColors.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: active,
                                onChanged: (v) async {
                                  await AdminStateScope.of(context).api.patchJson('/api/admin/coupons/$id', {'isActive': v});
                                  await _load();
                                },
                              ),
                              IconButton(
                                onPressed: () => _openCouponEditor(c),
                                icon: const Icon(Icons.edit_outlined, size: 19),
                              ),
                              IconButton(
                                onPressed: () async {
                                  await AdminStateScope.of(context).api.deleteJson('/api/admin/coupons/$id');
                                  await _load();
                                },
                                icon: const Icon(Icons.delete_outline_rounded, color: AdminColors.danger),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 70),
                ],
              ),
            ),
    );
  }
}
