import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _titleCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  String _target = 'all';
  String _type = 'promo';
  bool _sending = false;
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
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
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/notifications');
      if (mounted) {
        setState(() => _items = ((res['items'] as List?) ?? []).cast<Map<String, dynamic>>());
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
      if (mounted) showAdminSnack(context, 'Notification sent.');
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_error != null) AdminErrorBanner(message: _error!, onRetry: _load),
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Send Push Notification', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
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
                          DropdownMenuItem(value: 'all', child: Text('All Users')),
                          DropdownMenuItem(value: 'retail', child: Text('Retail')),
                          DropdownMenuItem(value: 'wholesale', child: Text('Wholesale')),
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
                        ],
                        onChanged: (v) => setState(() => _type = v ?? 'promo'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: Text(_sending ? 'Sending...' : 'Broadcast Notification'),
                  ),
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
                              'Target: ${n['target']} • Type: ${n['type']} • ${formatDate(n['createdAt'])}',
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
    );
  }
}
