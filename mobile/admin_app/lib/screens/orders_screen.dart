import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  static const _statuses = [
    'all',
    'pending',
    'confirmed',
    'processing',
    'dispatched',
    'completed',
    'cancelled',
  ];

  String _statusFilter = 'all';
  List<Map<String, dynamic>> _orders = [];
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
        '/api/admin/orders',
        query: _statusFilter == 'all' ? null : {'status': _statusFilter},
      );
      if (mounted) {
        setState(() {
          _orders = ((res['items'] as List?) ?? []).cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateOrder(String id, Map<String, dynamic> patch, String successMsg) async {
    try {
      await AdminStateScope.of(context).api.patchJson('/api/admin/orders/$id', patch);
      if (mounted) showAdminSnack(context, successMsg);
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), isError: true);
    }
  }

  Future<void> _openCreateOrderDialog() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
    final pinCtrl = TextEditingController();
    final itemCtrl = TextEditingController(text: 'Fresh Tender Coconut');
    final qtyCtrl = TextEditingController(text: '10');
    final priceCtrl = TextEditingController(text: '40');
    final driverCtrl = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Manual Order'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Customer Name *')),
              const SizedBox(height: 10),
              TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone')),
              const SizedBox(height: 10),
              TextField(controller: addrCtrl, decoration: const InputDecoration(labelText: 'Delivery Address')),
              const SizedBox(height: 10),
              TextField(controller: pinCtrl, decoration: const InputDecoration(labelText: 'PIN Code')),
              const SizedBox(height: 10),
              TextField(controller: itemCtrl, decoration: const InputDecoration(labelText: 'Product Name')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Qty'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Unit Price (₹)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(controller: driverCtrl, decoration: const InputDecoration(labelText: 'Assigned Driver (optional)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              final qty = int.tryParse(qtyCtrl.text.trim()) ?? 1;
              final unit = double.tryParse(priceCtrl.text.trim()) ?? 0;
              final total = qty * unit;
              try {
                await AdminStateScope.of(context).api.postJson('/api/admin/orders', {
                  'customerName': nameCtrl.text.trim(),
                  'customerPhone': phoneCtrl.text.trim(),
                  'deliveryAddress': addrCtrl.text.trim(),
                  'pinCode': pinCtrl.text.trim(),
                  'assignedDriver': driverCtrl.text.trim(),
                  'items': [
                    {
                      'productName': itemCtrl.text.trim(),
                      'quantity': qty,
                      'unitPrice': unit,
                      'total': total,
                    }
                  ],
                  'subtotal': total,
                  'totalAmount': total,
                  'status': 'pending',
                });
                if (ctx.mounted) Navigator.pop(ctx, true);
              } catch (e) {
                if (ctx.mounted) showAdminSnack(ctx, e.toString(), isError: true);
              }
            },
            child: const Text('Create Order'),
          ),
        ],
      ),
    );

    if (created == true) {
      if (mounted) showAdminSnack(context, 'Order created.');
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _statuses.map((s) {
                      final selected = _statusFilter == s;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(s.toUpperCase()),
                          selected: selected,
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
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _openCreateOrderDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('New'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const AdminLoadingView(label: 'Loading orders...')
              : RefreshIndicator(
                  onRefresh: _load,
                  child: _orders.isEmpty
                      ? ListView(
                          children: const [
                            AdminEmptyState(
                              icon: Icons.shopping_bag_outlined,
                              title: 'No orders found',
                              subtitle: 'Orders from website, app, UPI, or manual entries appear here.',
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _orders.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, idx) {
                            final o = _orders[idx];
                            final id = o['_id'].toString();
                            final status = (o['status'] ?? 'pending').toString();
                            final payStatus = (o['paymentStatus'] ?? 'pending').toString();
                            final delStatus = (o['deliveryStatus'] ?? 'unassigned').toString();
                            final items = (o['items'] as List?) ?? [];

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
                                          '${o['orderNumber'] ?? 'ORDER'} • ${o['customerName'] ?? ''}',
                                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                        ),
                                      ),
                                      AdminBadge(label: status.toUpperCase(), color: statusColor(status)),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${o['customerPhone'] ?? '-'} • ${formatCurrency(o['totalAmount'])} • ${o['paymentMethod'] ?? 'UPI'}',
                                    style: const TextStyle(fontSize: 13, color: AdminColors.textSecondary),
                                  ),
                                  if ((o['deliveryAddress'] ?? '').toString().isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      '${o['deliveryAddress']} ${o['pinCode'] ?? ''}',
                                      style: const TextStyle(fontSize: 12, color: AdminColors.textMuted),
                                    ),
                                  ],
                                  if (items.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: items.map((it) {
                                        final m = it as Map<String, dynamic>;
                                        return Chip(
                                          label: Text('${m['productName']} × ${m['quantity']}'),
                                          visualDensity: VisualDensity.compact,
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                  const Divider(height: 18),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      DropdownButton<String>(
                                        value: _statuses.contains(status) ? status : 'pending',
                                        dropdownColor: AdminColors.cardElevated,
                                        underline: const SizedBox.shrink(),
                                        items: _statuses
                                            .where((s) => s != 'all')
                                            .map((s) => DropdownMenuItem(value: s, child: Text('Order: $s', style: const TextStyle(fontSize: 12))))
                                            .toList(),
                                        onChanged: (v) {
                                          if (v != null) {
                                            _updateOrder(id, {'status': v}, 'Order status updated to $v');
                                          }
                                        },
                                      ),
                                      DropdownButton<String>(
                                        value: ['pending', 'paid', 'refunded', 'partial_refund'].contains(payStatus)
                                            ? payStatus
                                            : 'pending',
                                        dropdownColor: AdminColors.cardElevated,
                                        underline: const SizedBox.shrink(),
                                        items: ['pending', 'paid', 'refunded', 'partial_refund']
                                            .map((s) => DropdownMenuItem(value: s, child: Text('Pay: $s', style: const TextStyle(fontSize: 12))))
                                            .toList(),
                                        onChanged: (v) {
                                          if (v != null) {
                                            _updateOrder(id, {'paymentStatus': v}, 'Payment status updated');
                                          }
                                        },
                                      ),
                                      DropdownButton<String>(
                                        value: ['unassigned', 'assigned', 'out_for_delivery', 'delivered'].contains(delStatus)
                                            ? delStatus
                                            : 'unassigned',
                                        dropdownColor: AdminColors.cardElevated,
                                        underline: const SizedBox.shrink(),
                                        items: ['unassigned', 'assigned', 'out_for_delivery', 'delivered']
                                            .map((s) => DropdownMenuItem(value: s, child: Text('Delivery: $s', style: const TextStyle(fontSize: 12))))
                                            .toList(),
                                        onChanged: (v) {
                                          if (v != null) {
                                            _updateOrder(id, {'deliveryStatus': v}, 'Delivery status updated');
                                          }
                                        },
                                      ),
                                      if ((o['invoiceId'] ?? '').toString().isEmpty)
                                        OutlinedButton.icon(
                                          onPressed: () => _updateOrder(id, {'generateInvoice': true}, 'Invoice generated'),
                                          icon: const Icon(Icons.receipt_long_rounded, size: 15),
                                          label: const Text('Generate Invoice', style: TextStyle(fontSize: 12)),
                                        )
                                      else
                                        const AdminBadge(label: 'Invoiced', color: AdminColors.emeraldLight),
                                    ],
                                  ),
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
