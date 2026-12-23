import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _days = 30;
  Map<String, dynamic>? _data;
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
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/analytics', query: {'days': '$_days'});
      if (mounted) setState(() => _data = res);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = (_data?['summary'] as Map<String, dynamic>?) ?? {};
    final events = (_data?['events'] as Map<String, dynamic>?) ?? {};
    final byDevice = (events['byDevice'] as List?) ?? [];
    final topReferrers = (events['topReferrers'] as List?) ?? [];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [7, 30, 90].map((d) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('${d}D'),
                  selected: _days == d,
                  onSelected: (_) {
                    setState(() => _days = d);
                    _load();
                  },
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: _loading
              ? const AdminLoadingView(label: 'Loading analytics...')
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_error != null) AdminErrorBanner(message: _error!, onRetry: _load),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.45,
                        children: [
                          AdminStatCard(
                            label: 'Page Views',
                            value: '${summary['pageviews'] ?? events['pageviews'] ?? 0}',
                            icon: Icons.visibility_rounded,
                          ),
                          AdminStatCard(
                            label: 'Unique Sessions',
                            value: '${summary['uniqueSessions'] ?? events['uniqueSessions'] ?? 0}',
                            icon: Icons.devices_rounded,
                            color: AdminColors.info,
                          ),
                          AdminStatCard(
                            label: 'WhatsApp Clicks',
                            value: '${summary['whatsappClicks'] ?? events['whatsappClicks'] ?? 0}',
                            icon: Icons.chat_rounded,
                            color: AdminColors.emeraldLight,
                          ),
                          AdminStatCard(
                            label: 'Inquiries',
                            value: '${summary['inquiries'] ?? 0}',
                            icon: Icons.forum_rounded,
                            color: AdminColors.warning,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Text('Traffic by Device', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      if (byDevice.isEmpty)
                        const AdminCard(child: Text('No device data recorded yet.', style: TextStyle(color: AdminColors.textSecondary)))
                      else
                        AdminCard(
                          child: Column(
                            children: byDevice.map((d) {
                              final m = d as Map<String, dynamic>;
                              return ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text((m['_id'] ?? 'unknown').toString().toUpperCase(), style: const TextStyle(fontSize: 13)),
                                trailing: AdminBadge(label: '${m['count'] ?? 0}'),
                              );
                            }).toList(),
                          ),
                        ),
                      const SizedBox(height: 18),
                      const Text('Top Referrers', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      if (topReferrers.isEmpty)
                        const AdminCard(child: Text('No referrer data yet.', style: TextStyle(color: AdminColors.textSecondary)))
                      else
                        AdminCard(
                          child: Column(
                            children: topReferrers.map((r) {
                              final m = r as Map<String, dynamic>;
                              return ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text((m['_id'] ?? 'direct').toString(), style: const TextStyle(fontSize: 13)),
                                trailing: AdminBadge(label: '${m['count'] ?? 0}', color: AdminColors.info),
                              );
                            }).toList(),
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
