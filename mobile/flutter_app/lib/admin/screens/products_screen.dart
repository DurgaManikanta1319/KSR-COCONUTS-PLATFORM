import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../widgets/shared_widgets.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Map<String, dynamic>> _items = [];
  String _search = '';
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
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/products');
      if (mounted) {
        setState(() {
          _items = ((res['items'] as List?) ?? []).cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _patchProduct(String id, Map<String, dynamic> patch) async {
    try {
      await AdminStateScope.of(context).api.patchJson('/api/admin/products/$id', patch);
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), isError: true);
    }
  }

  Future<void> _deleteProduct(String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Delete "$name"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.danger, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await AdminStateScope.of(context).api.deleteJson('/api/admin/products/$id');
      if (mounted) showAdminSnack(context, 'Product deleted.');
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), isError: true);
    }
  }

  Future<void> _openEditor([Map<String, dynamic>? existing]) async {
    final isEdit = existing != null;
    final slugCtrl = TextEditingController(text: existing?['slug']?.toString() ?? '');
    final titleEnCtrl = TextEditingController(text: existing?['title']?['en']?.toString() ?? '');
    final titleTeCtrl = TextEditingController(text: existing?['title']?['te']?.toString() ?? '');
    final descEnCtrl = TextEditingController(text: existing?['desc']?['en']?.toString() ?? '');
    final catCtrl = TextEditingController(text: existing?['category']?.toString() ?? 'Tender');
    final priceCtrl = TextEditingController(text: existing?['price']?.toString() ?? '₹40 / pc');
    final retailCtrl = TextEditingController(text: (existing?['retailPrice'] ?? 40).toString());
    final wholesaleCtrl = TextEditingController(text: (existing?['wholesalePrice'] ?? 32).toString());
    final stockQtyCtrl = TextEditingController(text: (existing?['stockQty'] ?? 100).toString());
    final badgeCtrl = TextEditingController(text: existing?['badge']?.toString() ?? '');
    final imageCtrl = TextEditingController(text: existing?['image']?.toString() ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(isEdit ? 'Edit Product' : 'Add Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: slugCtrl, enabled: !isEdit, decoration: const InputDecoration(labelText: 'Slug * (e.g. tender-coconut)')),
              const SizedBox(height: 10),
              TextField(controller: titleEnCtrl, decoration: const InputDecoration(labelText: 'Title (English) *')),
              const SizedBox(height: 10),
              TextField(controller: titleTeCtrl, decoration: const InputDecoration(labelText: 'Title (Telugu)')),
              const SizedBox(height: 10),
              TextField(controller: descEnCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Description (English) *')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Category'))),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(controller: badgeCtrl, decoration: const InputDecoration(labelText: 'Badge'))),
                ],
              ),
              const SizedBox(height: 10),
              TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Display Price (e.g. ₹40 / pc)')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: retailCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Retail ₹'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: wholesaleCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Wholesale ₹'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: stockQtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stock Qty'))),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: imageCtrl,
                onChanged: (_) => setLocal(() {}),
                decoration: const InputDecoration(labelText: 'Image URL / Uploaded Data'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (imageCtrl.text.trim().isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: KsrImage(path: imageCtrl.text.trim(), width: 48, height: 48),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 1200,
                          imageQuality: 80,
                        );
                        if (picked == null) return;
                        final bytes = await picked.readAsBytes();
                        final dataUrl = 'data:image/jpeg;base64,${base64Encode(bytes)}';
                        setLocal(() => imageCtrl.text = dataUrl);
                      },
                      icon: const Icon(Icons.photo_library_rounded, size: 18),
                      label: const Text('Pick Photo from Device'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (slugCtrl.text.trim().isEmpty || titleEnCtrl.text.trim().isEmpty) return;
              final payload = {
                'slug': slugCtrl.text.trim(),
                'title': {'en': titleEnCtrl.text.trim(), 'te': titleTeCtrl.text.trim()},
                'desc': {'en': descEnCtrl.text.trim().isEmpty ? titleEnCtrl.text.trim() : descEnCtrl.text.trim(), 'te': ''},
                'category': catCtrl.text.trim(),
                'price': priceCtrl.text.trim(),
                'retailPrice': double.tryParse(retailCtrl.text.trim()) ?? 0,
                'wholesalePrice': double.tryParse(wholesaleCtrl.text.trim()) ?? 0,
                'stockQty': int.tryParse(stockQtyCtrl.text.trim()) ?? 0,
                'stock': (int.tryParse(stockQtyCtrl.text.trim()) ?? 0) > 0,
                'badge': badgeCtrl.text.trim(),
                'image': imageCtrl.text.trim(),
              };
              try {
                final api = AdminStateScope.of(context).api;
                if (isEdit) {
                  await api.patchJson('/api/admin/products/${existing['_id']}', payload);
                } else {
                  await api.postJson('/api/admin/products', payload);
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

    if (saved == true) {
      if (mounted) showAdminSnack(context, isEdit ? 'Product updated.' : 'Product created.');
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _items.where((p) {
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      final title = (p['title']?['en'] ?? '').toString().toLowerCase();
      final slug = (p['slug'] ?? '').toString().toLowerCase();
      return title.contains(q) || slug.contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: const InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: Icon(Icons.search_rounded, size: 18),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: () => _openEditor(),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const AdminLoadingView(label: 'Loading products...')
              : RefreshIndicator(
                  onRefresh: _load,
                  child: filtered.isEmpty
                      ? ListView(
                          children: const [
                            AdminEmptyState(icon: Icons.inventory_2_outlined, title: 'No products found'),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, idx) {
                            final p = filtered[idx];
                            final id = p['_id'].toString();
                            final title = (p['title']?['en'] ?? p['slug'] ?? 'Product').toString();
                            final inStock = p['stock'] == true;
                            final featured = p['isFeatured'] == true;

                            return AdminCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_error != null && idx == 0)
                                    AdminErrorBanner(message: _error!, onRetry: _load),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${p['category'] ?? ''} • ${p['price'] ?? ''} • Qty: ${p['stockQty'] ?? 0}',
                                              style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary),
                                            ),
                                          ],
                                        ),
                                      ),
                                      AdminBadge(
                                        label: inStock ? 'In Stock' : 'Out of Stock',
                                        color: inStock ? AdminColors.emeraldLight : AdminColors.danger,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      FilterChip(
                                        label: const Text('In Stock'),
                                        selected: inStock,
                                        onSelected: (v) => _patchProduct(id, {'stock': v}),
                                      ),
                                      const SizedBox(width: 8),
                                      FilterChip(
                                        label: const Text('Featured'),
                                        selected: featured,
                                        onSelected: (v) => _patchProduct(id, {'isFeatured': v}),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        onPressed: () => _openEditor(p),
                                        icon: const Icon(Icons.edit_outlined, size: 19),
                                      ),
                                      IconButton(
                                        onPressed: () => _deleteProduct(id, title),
                                        icon: const Icon(Icons.delete_outline_rounded, size: 19, color: AdminColors.danger),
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
    );
  }
}
