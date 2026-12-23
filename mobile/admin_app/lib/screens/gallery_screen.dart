import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  List<Map<String, dynamic>> _items = [];
  String _category = 'all';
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
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/gallery');
      if (mounted) setState(() => _items = ((res['items'] as List?) ?? []).cast<Map<String, dynamic>>());
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openAddDialog() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final srcCtrl = TextEditingController();
    String category = 'harvesting';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Add Gallery Photo'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title (EN) *')),
                const SizedBox(height: 10),
                TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    DropdownMenuItem(value: 'harvesting', child: Text('Harvesting')),
                    DropdownMenuItem(value: 'packing', child: Text('Packing')),
                    DropdownMenuItem(value: 'loading', child: Text('Loading')),
                    DropdownMenuItem(value: 'events', child: Text('Events')),
                  ],
                  onChanged: (v) => setLocal(() => category = v ?? 'harvesting'),
                ),
                const SizedBox(height: 10),
                TextField(controller: srcCtrl, decoration: const InputDecoration(labelText: 'Image URL *')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty || srcCtrl.text.trim().isEmpty) return;
                try {
                  await AdminStateScope.of(context).api.postJson('/api/admin/gallery', {
                    'title': {'en': titleCtrl.text.trim(), 'te': ''},
                    'description': {'en': descCtrl.text.trim(), 'te': ''},
                    'category': category,
                    'src': srcCtrl.text.trim(),
                  });
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } catch (e) {
                  if (ctx.mounted) showAdminSnack(ctx, e.toString(), isError: true);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      if (mounted) showAdminSnack(context, 'Gallery item added.');
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _items.where((i) => _category == 'all' || i['category'] == _category).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AdminColors.emerald,
        foregroundColor: const Color(0xFF042217),
        onPressed: _openAddDialog,
        icon: const Icon(Icons.add_a_photo_rounded),
        label: const Text('Add Photo', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['all', 'harvesting', 'packing', 'loading', 'events'].map((c) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(c.toUpperCase()),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const AdminLoadingView(label: 'Loading gallery...')
                : RefreshIndicator(
                    onRefresh: _load,
                    child: filtered.isEmpty
                        ? ListView(
                            children: const [AdminEmptyState(icon: Icons.photo_library_outlined, title: 'No gallery items')],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (context, idx) {
                              final g = filtered[idx];
                              final id = g['_id'].toString();
                              final active = g['isActive'] == true;
                              return AdminCard(
                                child: Row(
                                  children: [
                                    if (_error != null && idx == 0)
                                      AdminErrorBanner(message: _error!, onRetry: _load),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        (g['src'] ?? '').toString(),
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Container(
                                          width: 56,
                                          height: 56,
                                          color: AdminColors.cardElevated,
                                          child: const Icon(Icons.image_not_supported_outlined, size: 22),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text((g['title']?['en'] ?? 'Photo').toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                          Text((g['category'] ?? '').toString().toUpperCase(), style: const TextStyle(fontSize: 11, color: AdminColors.emeraldLight)),
                                        ],
                                      ),
                                    ),
                                    Switch(
                                      value: active,
                                      onChanged: (v) async {
                                        await AdminStateScope.of(context).api.patchJson('/api/admin/gallery/$id', {'isActive': v});
                                        await _load();
                                      },
                                    ),
                                    IconButton(
                                      onPressed: () async {
                                        await AdminStateScope.of(context).api.deleteJson('/api/admin/gallery/$id');
                                        await _load();
                                      },
                                      icon: const Icon(Icons.delete_outline_rounded, color: AdminColors.danger),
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
