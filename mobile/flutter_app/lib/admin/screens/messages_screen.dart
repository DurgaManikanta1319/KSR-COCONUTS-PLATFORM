   import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';
import '../widgets/android_notification_preview.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _categories = [];
  String _selectedCategory = 'all';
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
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/messages');
      if (mounted) {
        setState(() {
          _items = ((res['items'] as List?) ?? []).cast<Map<String, dynamic>>();
          _categories = ((res['categories'] as List?) ?? []).cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<String> _extractPlaceholders(String text) {
    final matches = RegExp(r'\{([a-zA-Z0-9_]+)\}').allMatches(text);
    return matches.map((m) => m.group(1)!).toSet().toList();
  }

  Future<void> _openEditor([Map<String, dynamic>? existing]) async {
    final isEdit = existing != null;
    String category = (existing?['category'] ?? (_selectedCategory == 'all' ? 'app_announcements' : _selectedCategory)).toString();
    final triggerCtrl = TextEditingController(text: (existing?['trigger'] ?? '').toString());
    final titleCtrl = TextEditingController(text: (existing?['title'] ?? '').toString());
    final msgCtrl = TextEditingController(text: (existing?['message'] ?? '').toString());
    String target = (existing?['target'] ?? 'all').toString();
    String scheduleMode = (existing?['scheduleMode'] ?? 'immediate').toString();
    final timeCtrl = TextEditingController(text: (existing?['scheduleTime'] ?? '06:00').toString());
    final dtCtrl = TextEditingController(
      text: existing?['scheduledAt'] != null ? existing!['scheduledAt'].toString().substring(0, 16) : '',
    );
    bool autoSend = existing?['autoSend'] == true;

    final catIds = _categories.map((c) => c['id'].toString()).toList();
    if (catIds.isNotEmpty && !catIds.contains(category)) {
      category = catIds.first;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(isEdit ? 'Edit Message Template' : 'Create Custom Message'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (catIds.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: _categories
                        .map((c) => DropdownMenuItem(
                              value: c['id'].toString(),
                              child: Text(c['label'].toString(), overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (v) => setLocal(() => category = v ?? category),
                  ),
                const SizedBox(height: 10),
                TextField(controller: triggerCtrl, decoration: const InputDecoration(labelText: 'Trigger / Occasion *')),
                const SizedBox(height: 10),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Notification Title *')),
                const SizedBox(height: 10),
                TextField(controller: msgCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Message Text *')),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: ['all', 'app', 'website'].contains(target) ? target : 'all',
                        decoration: const InputDecoration(labelText: 'Target'),
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All')),
                          DropdownMenuItem(value: 'app', child: Text('App')),
                          DropdownMenuItem(value: 'website', child: Text('Web')),
                        ],
                        onChanged: (v) => setLocal(() => target = v ?? 'all'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: ['immediate', 'daily_time', 'scheduled_datetime'].contains(scheduleMode)
                            ? scheduleMode
                            : 'immediate',
                        decoration: const InputDecoration(labelText: 'Auto-Timing'),
                        items: const [
                          DropdownMenuItem(value: 'immediate', child: Text('Manual')),
                          DropdownMenuItem(value: 'daily_time', child: Text('Daily Time')),
                          DropdownMenuItem(value: 'scheduled_datetime', child: Text('Date & Time')),
                        ],
                        onChanged: (v) => setLocal(() => scheduleMode = v ?? 'immediate'),
                      ),
                    ),
                  ],
                ),
                if (scheduleMode == 'daily_time') ...[
                  const SizedBox(height: 10),
                  TextField(controller: timeCtrl, decoration: const InputDecoration(labelText: 'Daily Time (HH:MM IST)')),
                ],
                if (scheduleMode == 'scheduled_datetime') ...[
                  const SizedBox(height: 10),
                  TextField(controller: dtCtrl, decoration: const InputDecoration(labelText: 'ISO DateTime (YYYY-MM-DDTHH:MM)')),
                ],
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Enable Auto-Timing Push', style: TextStyle(fontSize: 13)),
                  value: autoSend,
                  onChanged: (v) => setLocal(() => autoSend = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (triggerCtrl.text.trim().isEmpty ||
                    titleCtrl.text.trim().isEmpty ||
                    msgCtrl.text.trim().isEmpty) {
                  return;
                }
                final payload = {
                  'category': category,
                  'trigger': triggerCtrl.text.trim(),
                  'title': titleCtrl.text.trim(),
                  'message': msgCtrl.text.trim(),
                  'target': target,
                  'autoSend': autoSend,
                  'scheduleMode': scheduleMode,
                  'scheduleTime': timeCtrl.text.trim(),
                  'scheduledAt': dtCtrl.text.trim().isNotEmpty ? dtCtrl.text.trim() : null,
                };
                try {
                  final api = AdminStateScope.of(context).api;
                  if (isEdit) {
                    await api.patchJson('/api/admin/messages/${existing['_id']}', payload);
                  } else {
                    await api.postJson('/api/admin/messages', payload);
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

    if (ok == true) {
      if (mounted) showAdminSnack(context, isEdit ? 'Template updated.' : 'Custom message created.');
      await _load();
    }
  }

  String _resolvePreviewText(String raw, Map<String, TextEditingController> ctrls) {
    var out = raw;
    for (final entry in ctrls.entries) {
      final v = entry.value.text.trim();
      if (v.isNotEmpty) {
        out = out.replaceAll('{${entry.key}}', v);
      }
    }
    return out;
  }

  Future<void> _openPushModal(Map<String, dynamic> doc) async {
    final keys = _extractPlaceholders('${doc['title'] ?? ''} ${doc['message'] ?? ''}');
    final ctrls = {for (final k in keys) k: TextEditingController()};
    final schedCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Push: ${doc['trigger'] ?? 'Alert'}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text((doc['message'] ?? '').toString(), style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary)),
              if (keys.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Fill Placeholders (optional):', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                ...keys.map((k) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TextField(
                        controller: ctrls[k],
                        decoration: InputDecoration(labelText: '{$k}'),
                      ),
                    )),
              ],
              const SizedBox(height: 8),
              TextField(
                controller: schedCtrl,
                decoration: const InputDecoration(
                  labelText: 'Schedule ISO DateTime (optional)',
                  hintText: 'Leave empty to push now',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          OutlinedButton.icon(
            onPressed: () => showAndroidNotificationPreview(
              ctx,
              title: _resolvePreviewText((doc['title'] ?? doc['trigger'] ?? '').toString(), ctrls),
              message: _resolvePreviewText((doc['message'] ?? '').toString(), ctrls),
              showConfirm: false,
            ),
            icon: const Icon(Icons.visibility_rounded, size: 16),
            label: const Text('Preview'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              final resolvedTitle = _resolvePreviewText((doc['title'] ?? doc['trigger'] ?? '').toString(), ctrls);
              final resolvedBody = _resolvePreviewText((doc['message'] ?? '').toString(), ctrls);
              final isScheduled = schedCtrl.text.trim().isNotEmpty;
              final confirmed = await showAndroidNotificationPreview(
                ctx,
                title: resolvedTitle,
                message: resolvedBody,
                confirmLabel: isScheduled ? 'Confirm & Schedule' : 'Confirm & Push Now',
              );
              if (confirmed != true || !ctx.mounted) return;
              final vars = {for (final e in ctrls.entries) e.key: e.value.text.trim()};
              try {
                await AdminStateScope.of(context).api.postJson('/api/admin/messages', {
                  'action': 'push',
                  'templateId': doc['_id'],
                  'variables': vars,
                  'scheduledAt': isScheduled ? schedCtrl.text.trim() : null,
                });
                if (ctx.mounted) Navigator.pop(ctx, true);
              } catch (e) {
                if (ctx.mounted) showAdminSnack(ctx, e.toString(), isError: true);
              }
            },
            icon: const Icon(Icons.send_rounded, size: 16),
            label: const Text('Preview & Push'),
          ),
        ],
      ),
    );

    if (ok == true && mounted) {
      showAdminSnack(context, 'Notification dispatched / scheduled!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filtered = _items.where((m) {
      if (_selectedCategory != 'all' && m['category'] != _selectedCategory) return false;
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return (m['trigger'] ?? '').toString().toLowerCase().contains(q) ||
          (m['title'] ?? '').toString().toLowerCase().contains(q) ||
          (m['message'] ?? '').toString().toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add_comment_rounded),
        label: const Text('Custom Msg', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: const InputDecoration(
                      hintText: 'Search triggers or message text...',
                      prefixIcon: Icon(Icons.search_rounded, size: 18),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      final res = await AdminStateScope.of(context).api.postJson('/api/cron/notifications', {});
                      final count = res['dispatched'] ?? 0;
                      if (mounted) {
                        showAdminSnack(context, 'Auto-alert cron ran: $count notification(s) dispatched.');
                      }
                    } catch (e) {
                      if (mounted) showAdminSnack(context, e.toString(), isError: true);
                    }
                  },
                  icon: const Icon(Icons.schedule_send_rounded, size: 17),
                  label: const Text('Run Cron'),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text('All (${_items.length})'),
                    selected: _selectedCategory == 'all',
                    onSelected: (_) => setState(() => _selectedCategory = 'all'),
                  ),
                ),
                ..._categories.map((c) {
                  final id = c['id'].toString();
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(c['label'].toString()),
                      selected: _selectedCategory == id,
                      onSelected: (_) => setState(() => _selectedCategory = id),
                    ),
                  );
                }),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const AdminLoadingView(label: 'Loading MongoDB message library...')
                : RefreshIndicator(
                    onRefresh: _load,
                    child: filtered.isEmpty
                        ? ListView(
                            children: const [
                              AdminEmptyState(icon: Icons.chat_bubble_outline_rounded, title: 'No message templates'),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 84),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (context, idx) {
                              final doc = filtered[idx];
                              final id = doc['_id'].toString();
                              final auto = doc['autoSend'] == true;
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
                                            (doc['trigger'] ?? '').toString(),
                                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                                          ),
                                        ),
                                        if (doc['isCustom'] == true)
                                          const Padding(
                                            padding: EdgeInsets.only(right: 6),
                                            child: AdminBadge(label: 'CUSTOM', color: AdminColors.info),
                                          ),
                                        if (auto)
                                          AdminBadge(
                                            label: doc['scheduleMode'] == 'daily_time'
                                                ? 'Daily ${doc['scheduleTime']}'
                                                : 'AUTO',
                                            color: AdminColors.warning,
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      (doc['title'] ?? '').toString(),
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cs.primary),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      (doc['message'] ?? '').toString(),
                                      style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary, height: 1.4),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Switch(
                                          value: auto,
                                          onChanged: (v) async {
                                            await AdminStateScope.of(context).api.patchJson('/api/admin/messages/$id', {'autoSend': v});
                                            await _load();
                                          },
                                        ),
                                        const Text('Auto', style: TextStyle(fontSize: 11)),
                                        const Spacer(),
                                        ElevatedButton.icon(
                                          onPressed: () => _openPushModal(doc),
                                          icon: const Icon(Icons.send_rounded, size: 15),
                                          label: const Text('Push', style: TextStyle(fontSize: 12)),
                                        ),
                                        IconButton(
                                          onPressed: () => _openEditor(doc),
                                          icon: const Icon(Icons.edit_outlined, size: 19),
                                        ),
                                        IconButton(
                                          onPressed: () async {
                                            await AdminStateScope.of(context).api.deleteJson('/api/admin/messages/$id');
                                            await _load();
                                          },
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
      ),
    );
  }
}
