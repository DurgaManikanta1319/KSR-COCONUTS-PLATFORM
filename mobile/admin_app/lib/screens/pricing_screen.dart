import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class PricingScreen extends StatefulWidget {
  const PricingScreen({super.key});

  @override
  State<PricingScreen> createState() => _PricingScreenState();
}

class _PricingScreenState extends State<PricingScreen> {
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _history = [];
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
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/pricing');
      if (mounted) {
        setState(() {
          _products = ((res['products'] as List?) ?? []).cast<Map<String, dynamic>>();
          _history = ((res['history'] as List?) ?? []).cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _editPrice(Map<String, dynamic> p) async {
    final title = (p['title']?['en'] ?? p['slug'] ?? 'Product').toString();
    final priceCtrl = TextEditingController(text: (p['price'] ?? '').toString());
    final retailCtrl = TextEditingController(text: (p['retailPrice'] ?? 0).toString());
    final wholesaleCtrl = TextEditingController(text: (p['wholesalePrice'] ?? 0).toString());
    final discountCtrl = TextEditingController(text: (p['discountPercent'] ?? 0).toString());
    final reasonCtrl = TextEditingController(text: 'Seasonal price adjustment');
    bool notifyDrop = false;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Update Price: $title'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Display Price (e.g. ₹40 / pc)')),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: TextField(controller: retailCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Retail ₹'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: wholesaleCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Wholesale ₹'))),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(controller: discountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Discount %')),
                const SizedBox(height: 10),
                TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'Reason')),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Send Price Drop Alert', style: TextStyle(fontSize: 13)),
                  value: notifyDrop,
                  onChanged: (v) => setLocal(() => notifyDrop = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                try {
                  await AdminStateScope.of(context).api.postJson('/api/admin/pricing', {
                    'productId': p['_id'],
                    'price': priceCtrl.text.trim(),
                    'retailPrice': double.tryParse(retailCtrl.text.trim()) ?? 0,
                    'wholesalePrice': double.tryParse(wholesaleCtrl.text.trim()) ?? 0,
                    'discountPercent': double.tryParse(discountCtrl.text.trim()) ?? 0,
                    'reason': reasonCtrl.text.trim(),
                    'notifyPriceDrop': notifyDrop,
                  });
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } catch (e) {
                  if (ctx.mounted) showAdminSnack(ctx, e.toString(), isError: true);
                }
              },
              child: const Text('Update Price'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      if (mounted) showAdminSnack(context, 'Price updated.');
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const AdminLoadingView(label: 'Loading pricing...');

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_error != null) AdminErrorBanner(message: _error!, onRetry: _load),
          const Text('Product Pricing', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ..._products.map((p) {
            final title = (p['title']?['en'] ?? p['slug'] ?? 'Product').toString();
            final disc = (p['discountPercent'] ?? 0) as num;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AdminCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(
                            'Display: ${p['price'] ?? '-'} • Retail: ${formatCurrency(p['retailPrice'])} • Wholesale: ${formatCurrency(p['wholesalePrice'])}',
                            style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary),
                          ),
                          if (disc > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: AdminBadge(label: '$disc% OFF', color: AdminColors.emeraldLight),
                            ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _editPrice(p),
                      child: const Text('Edit'),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 18),
          const Text('Recent Price History', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (_history.isEmpty)
            const AdminCard(child: Text('No price changes logged yet.', style: TextStyle(color: AdminColors.textSecondary)))
          else
            AdminCard(
              child: Column(
                children: _history.map((h) {
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${h['productName']}: ${h['oldPrice']} → ${h['newPrice']}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: Text('${h['reason'] ?? ''} • ${h['changedBy'] ?? ''} • ${formatDate(h['createdAt'])}', style: const TextStyle(fontSize: 11, color: AdminColors.textMuted)),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
