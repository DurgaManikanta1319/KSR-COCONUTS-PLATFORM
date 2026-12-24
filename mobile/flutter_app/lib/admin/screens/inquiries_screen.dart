import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class InquiriesScreen extends StatefulWidget {
  const InquiriesScreen({super.key});

  @override
  State<InquiriesScreen> createState() => _InquiriesScreenState();
}

class _InquiriesScreenState extends State<InquiriesScreen> {
  static const _statuses = ['all', 'new', 'contacted', 'in_progress', 'resolved', 'closed'];
  String _statusFilter = 'all';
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
      final res = await AdminStateScope.of(context).api.getJson(
        '/api/admin/inquiries',
        query: _statusFilter == 'all' ? null : {'status': _statusFilter},
      );
      if (mounted) setState(() => _items = ((res['items'] as List?) ?? []).cast<Map<String, dynamic>>());
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _statuses.map((s) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(s.replaceAll('_', ' ').toUpperCase()),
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
              ? const AdminLoadingView(label: 'Loading enquiries...')
              : RefreshIndicator(
                  onRefresh: _load,
                  child: _items.isEmpty
                      ? ListView(
                          children: const [AdminEmptyState(icon: Icons.forum_outlined, title: 'No enquiries found')],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _items.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, idx) {
                            final q = _items[idx];
                            final id = q['_id'].toString();
                            final st = (q['status'] ?? 'new').toString();
                            final phone = (q['phone'] ?? '').toString();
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
                                          '${q['customerName'] ?? 'Customer'} (${q['section'] ?? 'contact'})',
                                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                        ),
                                      ),
                                      AdminBadge(label: st.replaceAll('_', ' ').toUpperCase(), color: statusColor(st)),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$phone • ${q['productName'] ?? ''} ${q['quantity'] ?? ''}',
                                    style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary),
                                  ),
                                  if ((q['message'] ?? '').toString().isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text((q['message'] ?? '').toString(), style: const TextStyle(fontSize: 13)),
                                  ],
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      DropdownButton<String>(
                                        value: _statuses.contains(st) ? st : 'new',
                                        dropdownColor: AdminColors.cardElevated,
                                        underline: const SizedBox.shrink(),
                                        items: _statuses
                                            .where((s) => s != 'all')
                                            .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12))))
                                            .toList(),
                                        onChanged: (v) async {
                                          if (v == null) return;
                                          await AdminStateScope.of(context).api.patchJson('/api/admin/inquiries/$id', {'status': v});
                                          await _load();
                                        },
                                      ),
                                      const Spacer(),
                                      if (phone.isNotEmpty)
                                        IconButton(
                                          onPressed: () => launchUrl(Uri(scheme: 'tel', path: phone)),
                                          icon: const Icon(Icons.call_rounded, color: AdminColors.emeraldLight, size: 19),
                                        ),
                                      IconButton(
                                        onPressed: () async {
                                          await AdminStateScope.of(context).api.deleteJson('/api/admin/inquiries/$id');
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
    );
  }
}
