import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  List<Map<String, dynamic>> _items = [];
  String _statusFilter = 'all';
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
        '/api/admin/invoices',
        query: _statusFilter == 'all' ? null : {'status': _statusFilter},
      );
      if (mounted) setState(() => _items = ((res['items'] as List?) ?? []).cast<Map<String, dynamic>>());
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openCreateInvoice() async {
    final custNameCtrl = TextEditingController();
    final custPhoneCtrl = TextEditingController();
    final custAddrCtrl = TextEditingController();
    final itemNameCtrl = TextEditingController(text: 'Fresh Tender Coconut');
    final qtyCtrl = TextEditingController(text: '100');
    final rateCtrl = TextEditingController(text: '32');
    String billType = 'TAX INVOICE';
    String status = 'pending';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Create Invoice / Bill'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: billType,
                  decoration: const InputDecoration(labelText: 'Bill Type'),
                  items: const [
                    DropdownMenuItem(value: 'TAX INVOICE', child: Text('TAX INVOICE')),
                    DropdownMenuItem(value: 'RETAIL BILL', child: Text('RETAIL BILL')),
                    DropdownMenuItem(value: 'WHOLESALE ESTIMATE', child: Text('WHOLESALE ESTIMATE')),
                    DropdownMenuItem(value: 'DELIVERY CHALLAN', child: Text('DELIVERY CHALLAN')),
                  ],
                  onChanged: (v) => setLocal(() => billType = v ?? 'TAX INVOICE'),
                ),
                const SizedBox(height: 10),
                TextField(controller: custNameCtrl, decoration: const InputDecoration(labelText: 'Customer Name *')),
                const SizedBox(height: 10),
                TextField(controller: custPhoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Customer Phone')),
                const SizedBox(height: 10),
                TextField(controller: custAddrCtrl, decoration: const InputDecoration(labelText: 'Address')),
                const SizedBox(height: 10),
                TextField(controller: itemNameCtrl, decoration: const InputDecoration(labelText: 'Item Name *')),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Qty'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: rateCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Rate ₹'))),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'Payment Status'),
                  items: const [
                    DropdownMenuItem(value: 'pending', child: Text('Pending')),
                    DropdownMenuItem(value: 'paid', child: Text('Paid')),
                    DropdownMenuItem(value: 'partial', child: Text('Partial')),
                  ],
                  onChanged: (v) => setLocal(() => status = v ?? 'pending'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (custNameCtrl.text.trim().isEmpty || itemNameCtrl.text.trim().isEmpty) return;
                final qty = double.tryParse(qtyCtrl.text.trim()) ?? 1;
                final rate = double.tryParse(rateCtrl.text.trim()) ?? 0;
                final total = qty * rate;
                final numStr = 'KSR-INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
                try {
                  await AdminStateScope.of(context).api.postJson('/api/admin/invoices', {
                    'invoiceNumber': numStr,
                    'billType': billType,
                    'status': status,
                    'issueDate': DateTime.now().toIso8601String().substring(0, 10),
                    'customer': {
                      'name': custNameCtrl.text.trim(),
                      'phone': custPhoneCtrl.text.trim(),
                      'email': '',
                      'address': custAddrCtrl.text.trim(),
                      'gstin': '',
                    },
                    'items': [
                      {
                        'name': itemNameCtrl.text.trim(),
                        'hsnCode': '0801',
                        'unit': 'pcs',
                        'quantity': qty,
                        'rate': rate,
                        'amount': total,
                      }
                    ],
                    'subtotal': total,
                    'grandTotal': total,
                    'amountPaid': status == 'paid' ? total : 0,
                    'balanceDue': status == 'paid' ? 0 : total,
                  });
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } catch (e) {
                  if (ctx.mounted) showAdminSnack(ctx, e.toString(), isError: true);
                }
              },
              child: const Text('Create Invoice'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      if (mounted) showAdminSnack(context, 'Invoice created.');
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
        onPressed: _openCreateInvoice,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Invoice', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['all', 'paid', 'pending', 'partial', 'cancelled'].map((s) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(s.toUpperCase()),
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
                ? const AdminLoadingView(label: 'Loading invoices...')
                : RefreshIndicator(
                    onRefresh: _load,
                    child: _items.isEmpty
                        ? ListView(
                            children: const [AdminEmptyState(icon: Icons.receipt_long_outlined, title: 'No invoices found')],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                            itemCount: _items.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (context, idx) {
                              final inv = _items[idx];
                              final id = inv['_id'].toString();
                              final st = (inv['status'] ?? 'pending').toString();
                              final cust = (inv['customer'] as Map?) ?? {};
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
                                            '${inv['invoiceNumber'] ?? ''} • ${cust['name'] ?? 'Customer'}',
                                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                          ),
                                        ),
                                        AdminBadge(label: st.toUpperCase(), color: statusColor(st)),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${inv['billType'] ?? 'TAX INVOICE'} • Total: ${formatCurrency(inv['grandTotal'])} • Balance: ${formatCurrency(inv['balanceDue'])}',
                                      style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Text(
                                          'Issued: ${inv['issueDate'] ?? formatDate(inv['createdAt'])}',
                                          style: const TextStyle(fontSize: 11, color: AdminColors.textMuted),
                                        ),
                                        const Spacer(),
                                        if (st != 'paid')
                                          OutlinedButton(
                                            onPressed: () async {
                                              await AdminStateScope.of(context).api.patchJson('/api/admin/invoices/$id', {
                                                'status': 'paid',
                                                'amountPaid': inv['grandTotal'] ?? 0,
                                                'balanceDue': 0,
                                              });
                                              await _load();
                                            },
                                            child: const Text('Mark Paid', style: TextStyle(fontSize: 12)),
                                          ),
                                        IconButton(
                                          onPressed: () async {
                                            await AdminStateScope.of(context).api.deleteJson('/api/admin/invoices/$id');
                                            await _load();
                                          },
                                          icon: const Icon(Icons.delete_outline_rounded, color: AdminColors.danger, size: 19),
                                        ),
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
      ),
    );
  }
}
