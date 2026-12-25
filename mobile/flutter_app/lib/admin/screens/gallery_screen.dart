import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../widgets/shared_widgets.dart';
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

  Future<void> _openEditor([Map<String, dynamic>? existing]) async {
    final isEdit = existing != null;
    final titleEnCtrl = TextEditingController(text: (existing?['title']?['en'] ?? '').toString());
    final titleTeCtrl = TextEditingController(text: (existing?['title']?['te'] ?? '').toString());
    final descEnCtrl = TextEditingController(text: (existing?['description']?['en'] ?? '').toString());
    final srcCtrl = TextEditingController(text: (existing?['src'] ?? '').toString());
    String category = (existing?['category'] ?? 'harvesting').toString();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(isEdit ? 'Edit Gallery Photo' : 'Add Gallery Photo'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleEnCtrl, decoration: const InputDecoration(labelText: 'Title (EN) *')),
                const SizedBox(height: 10),
                TextField(controller: titleTeCtrl, decoration: const InputDecoration(labelText: 'Title (TE)')),
                const SizedBox(height: 10),
                TextField(controller: descEnCtrl, decoration: const InputDecoration(labelText: 'Description (EN)')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: ['harvesting', 'packing', 'loading', 'events'].contains(category) ? category : 'harvesting',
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
                TextField(
                  controller: srcCtrl,
                  onChanged: (_) => setLocal(() {}),
                  decoration: const InputDecoration(labelText: 'Image URL / Uploaded Data *'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (srcCtrl.text.trim().isNotEmpty) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: KsrImage(path: srcCtrl.text.trim(), width: 48, height: 48),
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
                          setLocal(() => srcCtrl.text = dataUrl);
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
                if (titleEnCtrl.text.trim().isEmpty || srcCtrl.text.trim().isEmpty) return;
                final payload = {
                  'title': {'en': titleEnCtrl.text.trim(), 'te': titleTeCtrl.text.trim()},
                  'description': {'en': descEnCtrl.text.trim(), 'te': ''},
                  'category': category,
                  'src': srcCtrl.text.trim(),
                };
                try {
                  final api = AdminStateScope.of(context).api;
                  if (isEdit) {
                    await api.patchJson('/api/admin/gallery/${existing['_id']}', payload);
                  } else {
                    await api.postJson('/api/admin/gallery', payload);
                  }
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } catch (e) {
                  if (ctx.mounted) showAdminSnack(ctx, e.toString(), isError: true);
                }
              },
              child: Text(isEdit ? 'Save' : 'Add'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      if (mounted) showAdminSnack(context, isEdit ? 'Gallery item updated.' : 'Gallery item added.');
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
        onPressed: () => _openEditor(),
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
                                      child: KsrImage(
                                        path: (g['src'] ?? '').toString(),
                                        width: 56,
                                        height: 56,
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
                                      onPressed: () => _openEditor(g),
                                      icon: const Icon(Icons.edit_outlined, size: 19),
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
