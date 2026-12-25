import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';
import '../widgets/android_notification_preview.dart';
import 'messages_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  final _titleCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  String _target = 'all';
  String _type = 'promo';
  bool _sending = false;
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _libraryItems = [];
  String? _selectedTemplateId;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _titleCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = AdminStateScope.of(context).api;
      final results = await Future.wait([
        api.getJson('/api/admin/notifications'),
        api.getJson('/api/admin/messages').catchError((_) => <String, dynamic>{}),
      ]);
      if (mounted) {
        setState(() {
          _items = ((results[0]['items'] as List?) ?? []).cast<Map<String, dynamic>>();
          _libraryItems = ((results[1]['items'] as List?) ?? []).cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    if (_titleCtrl.text.trim().isEmpty || _msgCtrl.text.trim().isEmpty) {
      showAdminSnack(context, 'Title and message are required.', isError: true);
      return;
    }
    final confirmed = await showAndroidNotificationPreview(
      context,
      title: _titleCtrl.text.trim(),
      message: _msgCtrl.text.trim(),
      confirmLabel: 'Confirm & Push Now',
    );
    if (confirmed != true || !mounted) return;

    setState(() => _sending = true);
    try {
      await AdminStateScope.of(context).api.postJson('/api/admin/notifications', {
        'title': _titleCtrl.text.trim(),
        'message': _msgCtrl.text.trim(),
        'target': _target,
        'type': _type,
      });
      _titleCtrl.clear();
      _msgCtrl.clear();
      if (mounted) showAdminSnack(context, 'Android Native Push & Alert sent!');
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        TabBar(
          controller: _tabCtrl,
          indicatorColor: cs.primary,
          labelColor: cs.primary,
          unselectedLabelColor: AdminColors.textSecondary,
          tabs: const [
            Tab(text: 'Android Push & History'),
            Tab(text: 'Message Library & Auto-Alerts'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_error != null) AdminErrorBanner(message: _error!, onRetry: _load),
                    AdminCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Send Android Native Push & Alert', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 12),
                          if (_libraryItems.isNotEmpty) ...[
                            DropdownButtonFormField<String>(
                              initialValue: _selectedTemplateId,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'Choose from Message Library (${_libraryItems.length})',
                              ),
                              items: _libraryItems.map((m) {
                                final id = m['_id'].toString();
                                final cat = (m['category'] ?? '').toString().replaceAll('_', ' ');
                                return DropdownMenuItem(
                                  value: id,
                                  child: Text(
                                    '[$cat] ${m['trigger']} — ${m['title']}',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                );
                              }).toList(),
                              onChanged: (id) {
                                if (id == null) return;
                                final found = _libraryItems.firstWhere(
                                  (m) => m['_id'].toString() == id,
                                  orElse: () => {},
                                );
                                if (found.isEmpty) return;
                                setState(() {
                                  _selectedTemplateId = id;
                                  _titleCtrl.text = (found['title'] ?? '').toString();
                                  _msgCtrl.text = (found['message'] ?? '').toString();
                                  final t = (found['target'] ?? 'all').toString();
                                  if (['all', 'app', 'website'].contains(t)) _target = t;
                                  final nt = (found['notificationType'] ?? 'promo').toString();
                                  if (['promo', 'price_drop', 'festival', 'order', 'general'].contains(nt)) _type = nt;
                                });
                              },
                            ),
                            const SizedBox(height: 10),
                          ],
                          TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Notification Title *')),
                          const SizedBox(height: 10),
                          TextField(controller: _msgCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Message *')),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _target,
                                  decoration: const InputDecoration(labelText: 'Target'),
                                  items: const [
                                    DropdownMenuItem(value: 'all', child: Text('All (App + Web)')),
                                    DropdownMenuItem(value: 'app', child: Text('Android App Only')),
                                    DropdownMenuItem(value: 'website', child: Text('Website Only')),
                                  ],
                                  onChanged: (v) => setState(() => _target = v ?? 'all'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _type,
                                  decoration: const InputDecoration(labelText: 'Type'),
                                  items: const [
                                    DropdownMenuItem(value: 'promo', child: Text('Promo')),
                                    DropdownMenuItem(value: 'price_drop', child: Text('Price Drop')),
                                    DropdownMenuItem(value: 'festival', child: Text('Festival')),
                                    DropdownMenuItem(value: 'order', child: Text('Order Alert')),
                                    DropdownMenuItem(value: 'general', child: Text('General')),
                                  ],
                                  onChanged: (v) => setState(() => _type = v ?? 'promo'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => showAndroidNotificationPreview(
                                  context,
                                  title: _titleCtrl.text,
                                  message: _msgCtrl.text,
                                  showConfirm: false,
                                ),
                                icon: const Icon(Icons.visibility_rounded, size: 18),
                                label: const Text('Preview'),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _sending ? null : _send,
                                  icon: const Icon(Icons.send_rounded, size: 18),
                                  label: Text(_sending ? 'Sending...' : 'Preview & Push'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text('Notification History', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    if (_loading)
                      const AdminLoadingView(label: 'Loading history...')
                    else if (_items.isEmpty)
                      const AdminEmptyState(icon: Icons.notifications_none_rounded, title: 'No notifications sent yet')
                    else
                      ..._items.map((n) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AdminCard(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text((n['title'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                      const SizedBox(height: 4),
                                      Text((n['message'] ?? '').toString(), style: const TextStyle(fontSize: 13, color: AdminColors.textSecondary)),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Target: ${n['target']} • Type: ${n['type']} • ${n['status'] ?? 'sent'} • ${formatDate(n['createdAt'])}',
                                        style: const TextStyle(fontSize: 11, color: AdminColors.textMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () async {
                                    await AdminStateScope.of(context).api.deleteJson('/api/admin/notifications/${n['_id']}');
                                    await _load();
                                  },
                                  icon: const Icon(Icons.delete_outline_rounded, color: AdminColors.danger),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
              const MessagesScreen(),
            ],
          ),
        ),
      ],
    );
  }
}
