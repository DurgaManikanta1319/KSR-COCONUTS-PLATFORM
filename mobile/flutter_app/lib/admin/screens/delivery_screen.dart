import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({super.key});

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  List<Map<String, dynamic>> _zones = [];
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
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/delivery');
      if (mounted) {
        setState(() => _zones = ((res['items'] as List?) ?? []).cast<Map<String, dynamic>>());
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  static const Map<String, Map<String, dynamic>> _zoneRuleDefaults = {
    'local': {'minOrderQty': 50, 'perPieceCharge': 2, 'orderRequirement': 'Same-day delivery'},
    'rajahmundry': {'minOrderQty': 800, 'perPieceCharge': 2, 'orderRequirement': 'Order 1 day in advance'},
    'kakinada': {'minOrderQty': 800, 'perPieceCharge': 2, 'orderRequirement': 'Order 1 day in advance'},
    'amalapuram': {'minOrderQty': 800, 'perPieceCharge': 2, 'orderRequirement': 'Order 1 day in advance'},
    'yanam': {'minOrderQty': 800, 'perPieceCharge': 3, 'orderRequirement': 'Order 1 day in advance'},
    'samalkot': {'minOrderQty': 50, 'perPieceCharge': 2, 'orderRequirement': 'Confirm delivery schedule'},
    'westGodavari': {'minOrderQty': 50, 'perPieceCharge': 2, 'orderRequirement': 'Confirm delivery schedule'},
  };

  Future<void> _openEditor([Map<String, dynamic>? existing]) async {
    final isEdit = existing != null;
    final zKey = existing?['key']?.toString() ?? '';
    final defRule = _zoneRuleDefaults[zKey];
    final keyCtrl = TextEditingController(text: zKey);
    final nameCtrl = TextEditingController(text: existing?['name']?['en']?.toString() ?? '');
    final distCtrl = TextEditingController(text: existing?['distance']?.toString() ?? '0 - 15 km');
    final feeCtrl = TextEditingController(text: (existing?['baseFee'] ?? 50).toString());
    final freeQtyCtrl = TextEditingController(text: (existing?['freeQty'] ?? 20).toString());
    final minOrderCtrl = TextEditingController(
      text: (existing?['minOrderQty'] ?? defRule?['minOrderQty'] ?? 50).toString(),
    );
    final perPieceCtrl = TextEditingController(
      text: (existing?['perPieceCharge'] ?? defRule?['perPieceCharge'] ?? 2).toString(),
    );
    final reqCtrl = TextEditingController(
      text: (existing?['orderRequirement'] ?? defRule?['orderRequirement'] ?? 'Same-day delivery').toString(),
    );
    final timeCtrl = TextEditingController(text: existing?['timeRange']?.toString() ?? '2 - 4 Hours');
    final truckCtrl = TextEditingController(text: existing?['truckTime']?.toString() ?? 'Morning 6 AM');
    final pinsCtrl = TextEditingController(
      text: ((existing?['pinCodes'] as List?) ?? []).join(', '),
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEdit ? 'Edit Delivery Zone' : 'Add Delivery Zone'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: keyCtrl, enabled: !isEdit, decoration: const InputDecoration(labelText: 'Key * (e.g. local)')),
              const SizedBox(height: 10),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Zone Name (EN) *')),
              const SizedBox(height: 10),
              TextField(controller: distCtrl, decoration: const InputDecoration(labelText: 'Distance Range *')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: feeCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Base Fee ₹'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: freeQtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Free Qty'))),
                ],
              ),
              Row(
                children: [
                  Expanded(child: TextField(controller: minOrderCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Min Order (pcs)'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: perPieceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Charge ₹/piece'))),
                ],
              ),
              const SizedBox(height: 10),
              TextField(controller: reqCtrl, decoration: const InputDecoration(labelText: 'Order Requirement *')),
              const SizedBox(height: 10),
              TextField(controller: timeCtrl, decoration: const InputDecoration(labelText: 'Delivery Time Range *')),
              const SizedBox(height: 10),
              TextField(controller: truckCtrl, decoration: const InputDecoration(labelText: 'Truck Schedule *')),
              const SizedBox(height: 10),
              TextField(controller: pinsCtrl, decoration: const InputDecoration(labelText: 'PIN Codes (comma separated)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (keyCtrl.text.trim().isEmpty || nameCtrl.text.trim().isEmpty) return;
              final pins = pinsCtrl.text
                  .split(',')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
              final payload = {
                'key': keyCtrl.text.trim(),
                'name': {'en': nameCtrl.text.trim(), 'te': ''},
                'distance': distCtrl.text.trim(),
                'baseFee': double.tryParse(feeCtrl.text.trim()) ?? 0,
                'freeQty': int.tryParse(freeQtyCtrl.text.trim()) ?? 1,
                'minOrderQty': int.tryParse(minOrderCtrl.text.trim()) ?? 50,
                'perPieceCharge': double.tryParse(perPieceCtrl.text.trim()) ?? 2,
                'orderRequirement': reqCtrl.text.trim(),
                'timeRange': timeCtrl.text.trim(),
                'truckTime': truckCtrl.text.trim(),
                'pinCodes': pins,
              };
              try {
                final api = AdminStateScope.of(context).api;
                if (isEdit) {
                  await api.patchJson('/api/admin/delivery/${existing['_id']}', payload);
                } else {
                  await api.postJson('/api/admin/delivery', payload);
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
    );

    if (saved == true) {
      if (mounted) showAdminSnack(context, 'Delivery zone saved.');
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
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Zone', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: _loading
          ? const AdminLoadingView(label: 'Loading delivery zones...')
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null) AdminErrorBanner(message: _error!, onRetry: _load),
                  if (_zones.isEmpty)
                    const AdminEmptyState(icon: Icons.local_shipping_outlined, title: 'No delivery zones')
                  else
                    ..._zones.map((z) {
                      final id = z['_id'].toString();
                      final active = z['isActive'] == true;
                      final showInApp = z['showInApp'] != false;
                      final defRule = _zoneRuleDefaults[z['key']?.toString() ?? ''];
                      final minOrder = z['minOrderQty'] ?? defRule?['minOrderQty'] ?? 50;
                      final perPiece = z['perPieceCharge'] ?? defRule?['perPieceCharge'] ?? 2;
                      final req = (z['orderRequirement'] ?? defRule?['orderRequirement'] ?? 'Same-day delivery').toString();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AdminCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      (z['name']?['en'] ?? z['key'] ?? 'Zone').toString(),
                                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Min: $minOrder pcs • ₹$perPiece/piece • $req',
                                      style: const TextStyle(fontSize: 12, color: AdminColors.emerald, fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${z['distance']} • ETA: ${z['timeRange']}',
                                      style: const TextStyle(fontSize: 11, color: AdminColors.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('App', style: TextStyle(fontSize: 10, color: AdminColors.textMuted)),
                                  Switch(
                                    value: showInApp,
                                    onChanged: (v) async {
                                      await AdminStateScope.of(context).api.patchJson('/api/admin/delivery/$id', {'showInApp': v});
                                      await _load();
                                    },
                                  ),
                                ],
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('Web', style: TextStyle(fontSize: 10, color: AdminColors.textMuted)),
                                  Switch(
                                    value: active,
                                    onChanged: (v) async {
                                      await AdminStateScope.of(context).api.patchJson('/api/admin/delivery/$id', {'isActive': v});
                                      await _load();
                                    },
                                  ),
                                ],
                              ),
                              IconButton(
                                onPressed: () => _openEditor(z),
                                icon: const Icon(Icons.edit_outlined, size: 19),
                              ),
                              IconButton(
                                onPressed: () async {
                                  await AdminStateScope.of(context).api.deleteJson('/api/admin/delivery/$id');
                                  await _load();
                                },
                                icon: const Icon(Icons.delete_outline_rounded, size: 19, color: AdminColors.danger),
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
