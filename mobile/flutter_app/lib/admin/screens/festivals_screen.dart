import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class FestivalsScreen extends StatefulWidget {
  const FestivalsScreen({super.key});

  @override
  State<FestivalsScreen> createState() => _FestivalsScreenState();
}

class _FestivalsScreenState extends State<FestivalsScreen> {
  List<Map<String, dynamic>> _items = [];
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
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/festivals');
      if (mounted) setState(() => _items = ((res['items'] as List?) ?? []).cast<Map<String, dynamic>>());
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openEditor([Map<String, dynamic>? existing]) async {
    final isEdit = existing != null;
    final titleCtrl = TextEditingController(text: existing?['title']?['en']?.toString() ?? '');
    final titleTeCtrl = TextEditingController(text: existing?['title']?['te']?.toString() ?? '');
    final subCtrl = TextEditingController(text: existing?['subtitle']?['en']?.toString() ?? '');
    final subTeCtrl = TextEditingController(text: existing?['subtitle']?['te']?.toString() ?? '');
    final badgeCtrl = TextEditingController(text: existing?['badgeText']?.toString() ?? 'FESTIVAL SPECIAL');
    final codeCtrl = TextEditingController(text: existing?['offerCode']?.toString() ?? '');
    final imgCtrl = TextEditingController(text: existing?['imageUrl']?.toString() ?? '');
    String theme = existing?['theme']?.toString() ?? 'sankranti';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(isEdit ? 'Edit Festival Banner' : 'Add Festival Banner'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title (EN) *')),
                const SizedBox(height: 10),
                TextField(controller: titleTeCtrl, decoration: const InputDecoration(labelText: 'Title (TE)')),
                const SizedBox(height: 10),
                TextField(controller: subCtrl, decoration: const InputDecoration(labelText: 'Subtitle (EN)')),
                const SizedBox(height: 10),
                TextField(controller: subTeCtrl, decoration: const InputDecoration(labelText: 'Subtitle (TE)')),
                const SizedBox(height: 10),
                TextField(controller: badgeCtrl, decoration: const InputDecoration(labelText: 'Badge Text')),
                const SizedBox(height: 10),
                TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Offer Code')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: ['sankranti', 'diwali', 'ugadi', 'ganesh', 'custom'].contains(theme) ? theme : 'sankranti',
                  decoration: const InputDecoration(labelText: 'Theme'),
                  items: const [
                    DropdownMenuItem(value: 'sankranti', child: Text('Sankranti')),
                    DropdownMenuItem(value: 'diwali', child: Text('Diwali')),
                    DropdownMenuItem(value: 'ugadi', child: Text('Ugadi')),
                    DropdownMenuItem(value: 'ganesh', child: Text('Ganesh Chaturthi')),
                    DropdownMenuItem(value: 'custom', child: Text('Custom')),
                  ],
                  onChanged: (v) => setLocal(() => theme = v ?? 'sankranti'),
                ),
                const SizedBox(height: 10),
                TextField(controller: imgCtrl, decoration: const InputDecoration(labelText: 'Banner Image URL')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                final payload = {
                  'title': {'en': titleCtrl.text.trim(), 'te': titleTeCtrl.text.trim()},
                  'subtitle': {'en': subCtrl.text.trim(), 'te': subTeCtrl.text.trim()},
                  'badgeText': badgeCtrl.text.trim(),
                  'offerCode': codeCtrl.text.trim(),
                  'theme': theme,
                  'imageUrl': imgCtrl.text.trim(),
                };
                try {
                  final api = AdminStateScope.of(context).api;
                  if (isEdit) {
                    await api.patchJson('/api/admin/festivals/${existing['_id']}', payload);
                  } else {
                    await api.postJson('/api/admin/festivals', payload);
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
      if (mounted) showAdminSnack(context, 'Festival banner saved.');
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
        label: const Text('Add Banner', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: _loading
          ? const AdminLoadingView(label: 'Loading festival banners...')
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null) AdminErrorBanner(message: _error!, onRetry: _load),
                  if (_items.isEmpty)
                    const AdminEmptyState(icon: Icons.auto_awesome_outlined, title: 'No festival banners')
                  else
                    ..._items.map((f) {
                      final id = f['_id'].toString();
                      final active = f['isActive'] == true;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AdminCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text((f['title']?['en'] ?? 'Festival').toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${f['badgeText'] ?? ''} • Theme: ${f['theme'] ?? ''} • Code: ${f['offerCode'] ?? '-'}',
                                      style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: active,
                                onChanged: (v) async {
                                  await AdminStateScope.of(context).api.patchJson('/api/admin/festivals/$id', {'isActive': v});
                                  await _load();
                                },
                              ),
                              IconButton(onPressed: () => _openEditor(f), icon: const Icon(Icons.edit_outlined)),
                              IconButton(
                                onPressed: () async {
                                  await AdminStateScope.of(context).api.deleteJson('/api/admin/festivals/$id');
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
