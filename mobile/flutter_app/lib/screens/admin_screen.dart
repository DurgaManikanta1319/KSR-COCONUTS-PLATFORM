import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/shared_widgets.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  final _emailCtrl = TextEditingController(text: 'admin@ksrcoconuts.com');
  final _passCtrl = TextEditingController();
  late final TabController _tabCtrl;

  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _inquiries = [];
  List<Map<String, dynamic>> _payments = [];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppStateScope.of(context).api.isAdminLoggedIn) {
        _loadAll();
      }
    });
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final api = AppStateScope.of(context).api;
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await api.adminLogin(_emailCtrl.text, _passCtrl.text);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _loading = false;
        _error = err;
      });
      return;
    }
    await _loadAll();
  }

  Future<void> _loadAll() async {
    final api = AppStateScope.of(context).api;
    setState(() => _loading = true);
    final results = await Future.wait([
      api.fetchAdminList('products'),
      api.fetchAdminList('inquiries'),
      api.fetchAdminList('payments'),
    ]);
    if (!mounted) return;
    setState(() {
      _products = results[0];
      _inquiries = results[1];
      _payments = results[2];
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final loggedIn = state.api.isAdminLoggedIn;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Text('Owner / Admin Mode', style: tt.headlineMedium),
        actions: [
          if (loggedIn) ...[
            IconButton(
              onPressed: _loadAll,
              icon: const Icon(Icons.refresh_rounded),
            ),
            IconButton(
              onPressed: () {
                state.api.adminLogout();
                setState(() {});
              },
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
        ],
        bottom: loggedIn
            ? TabBar(
                controller: _tabCtrl,
                tabs: [
                  Tab(text: 'Stock (${_products.length})'),
                  Tab(text: 'Inquiries (${_inquiries.length})'),
                  Tab(text: 'UPI (${_payments.length})'),
                ],
              )
            : null,
      ),
      body: !loggedIn
          ? Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: cs.outline),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Admin Sign In', style: tt.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        'Connected to: ${state.api.baseUrl}',
                        style: tt.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Admin Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Admin Password',
                          prefixIcon: Icon(Icons.lock_outline_rounded),
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _error!,
                          style: TextStyle(color: cs.error, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _loading ? null : _login,
                          icon: const Icon(Icons.admin_panel_settings_rounded),
                          label: Text(_loading ? 'Signing in...' : 'Sign In to Dashboard'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : _loading
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(
                  controller: _tabCtrl,
                  children: [
                    _buildProductsTab(cs),
                    _buildInquiriesTab(cs),
                    _buildPaymentsTab(cs),
                  ],
                ),
    );
  }

  Widget _buildProductsTab(ColorScheme cs) {
    if (_products.isEmpty) {
      return const Center(child: Text('No products loaded from server.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _products.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final p = _products[i];
        final title = (p['title'] is Map) ? (p['title']['en'] ?? p['slug']) : (p['slug'] ?? 'Product');
        final inStock = p['stock'] == true;
        final id = (p['_id'] ?? '').toString();

        return Container(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outline),
          ),
          child: SwitchListTile(
            title: Text(title.toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: Text('${p['price'] ?? ''} • ${inStock ? 'In Stock' : 'Out of Stock'}'),
            value: inStock,
            onChanged: id.isEmpty
                ? null
                : (val) async {
                    setState(() => p['stock'] = val);
                    final ok = await AppStateScope.of(context).api.toggleAdminProductStock(id, val);
                    if (ok && mounted) {
                      AppStateScope.of(context).refreshSiteData();
                    }
                  },
          ),
        );
      },
    );
  }

  Widget _buildInquiriesTab(ColorScheme cs) {
    if (_inquiries.isEmpty) {
      return const Center(child: Text('No inquiries yet.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _inquiries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final inq = _inquiries[i];
        final phone = (inq['phone'] ?? '').toString();
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${inq['customerName'] ?? 'Customer'} (${inq['section'] ?? 'contact'})',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                  ),
                  if (phone.isNotEmpty)
                    IconButton(
                      onPressed: () => ApiService.callPhone(phone),
                      icon: const Icon(Icons.phone_rounded, size: 18),
                    ),
                ],
              ),
              if ((inq['productName'] ?? '').toString().isNotEmpty)
                Text('Product: ${inq['productName']} • Qty: ${inq['quantity'] ?? '-'}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
              if ((inq['message'] ?? '').toString().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(inq['message'].toString(), style: const TextStyle(fontSize: 12)),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentsTab(ColorScheme cs) {
    if (_payments.isEmpty) {
      return const Center(child: Text('No UPI payment records yet.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _payments.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final pay = _payments[i];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    (pay['orderRef'] ?? 'ORDER').toString(),
                    style: TextStyle(fontWeight: FontWeight.w800, color: cs.primary),
                  ),
                  Text(
                    '₹${pay['totalAmount'] ?? 0}',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${pay['productName'] ?? ''} × ${pay['quantity'] ?? 1}',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              Text(
                'Customer: ${pay['customerName'] ?? ''} • UTR: ${pay['utrNumber'] ?? 'N/A'}',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        );
      },
    );
  }
}
