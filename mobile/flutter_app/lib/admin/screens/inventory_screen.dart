import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _movements = [];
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
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/inventory');
      if (mounted) {
        setState(() {
          _products = ((res['products'] as List?) ?? []).cast<Map<String, dynamic>>();
          _movements = ((res['movements'] as List?) ?? []).cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openMovementDialog(Map<String, dynamic> p) async {
    final title = (p['title']?['en'] ?? p['slug'] ?? 'Product').toString();
    String type = 'in';
    final qtyCtrl = TextEditingController(text: '50');
    final thresholdCtrl = TextEditingController(text: (p['lowStockThreshold'] ?? 20).toString());
    final reasonCtrl = TextEditingController(text: 'Fresh farm harvest');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Stock Movement: $title'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Movement Type'),
                  items: const [
                    DropdownMenuItem(value: 'in', child: Text('Stock In (+)')),
                    DropdownMenuItem(value: 'out', child: Text('Stock Out (-)')),
                    DropdownMenuItem(value: 'damaged', child: Text('Damaged / Spoiled (-)')),
                    DropdownMenuItem(value: 'adjustment', child: Text('Set Exact Qty (=)')),
                  ],
                  onChanged: (v) => setLocal(() => type = v ?? 'in'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: thresholdCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Low Stock Threshold'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: reasonCtrl,
                  decoration: const InputDecoration(labelText: 'Reason / Note'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                try {
                  await AdminStateScope.of(context).api.postJson('/api/admin/inventory', {
                    'productId': p['_id'],
                    'type': type,
                    'quantity': int.tryParse(qtyCtrl.text.trim()) ?? 0,
                    'lowStockThreshold': int.tryParse(thresholdCtrl.text.trim()) ?? 20,
                    'reason': reasonCtrl.text.trim(),
                  });
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } catch (e) {
                  if (ctx.mounted) showAdminSnack(ctx, e.toString(), isError: true);
                }
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      if (mounted) showAdminSnack(context, 'Inventory updated.');
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const AdminLoadingView(label: 'Loading inventory...');

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_error != null) AdminErrorBanner(message: _error!, onRetry: _load),
          const Text('Current Stock Levels', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ..._products.map((p) {
            final title = (p['title']?['en'] ?? p['slug'] ?? 'Product').toString();
            final qty = (p['stockQty'] ?? 0) as num;
            final threshold = (p['lowStockThreshold'] ?? 20) as num;
            final damaged = (p['damagedQty'] ?? 0) as num;
            final isLow = qty <= threshold;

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
                            'Qty: $qty • Threshold: $threshold • Damaged: $damaged',
                            style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    AdminBadge(
                      label: qty <= 0 ? 'OUT' : (isLow ? 'LOW' : 'OK'),
                      color: qty <= 0 ? AdminColors.danger : (isLow ? AdminColors.warning : AdminColors.emeraldLight),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _openMovementDialog(p),
                      child: const Text('Update'),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 18),
          const Text('Recent Stock Movements', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (_movements.isEmpty)
            const AdminCard(child: Text('No stock movements recorded yet.', style: TextStyle(color: AdminColors.textSecondary)))
          else
            AdminCard(
              child: Column(
                children: _movements.map((m) {
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${m['productName']} (${m['type']}) : ${m['previousQty']} → ${m['newQty']}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: Text('${m['reason'] ?? ''} • ${m['performedBy'] ?? ''} • ${formatDate(m['createdAt'])}', style: const TextStyle(fontSize: 11, color: AdminColors.textMuted)),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
