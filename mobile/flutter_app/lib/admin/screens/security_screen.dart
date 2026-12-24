import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _auditLogs = [];
  List<Map<String, dynamic>> _loginHistory = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/security');
      if (mounted) {
        setState(() {
          _users = ((res['users'] as List?) ?? []).cast<Map<String, dynamic>>();
          _auditLogs = ((res['auditLogs'] as List?) ?? []).cast<Map<String, dynamic>>();
          _loginHistory = ((res['loginHistory'] as List?) ?? []).cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openCreateUser() async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String role = 'manager';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Add Admin User'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name *')),
              const SizedBox(height: 10),
              TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email *')),
              const SizedBox(height: 10),
              TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password (min 6 chars) *')),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: const [
                  DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  DropdownMenuItem(value: 'manager', child: Text('Manager')),
                  DropdownMenuItem(value: 'viewer', child: Text('Viewer')),
                ],
                onChanged: (v) => setLocal(() => role = v ?? 'manager'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                try {
                  await AdminStateScope.of(context).api.postJson('/api/admin/security', {
                    'name': nameCtrl.text.trim(),
                    'email': emailCtrl.text.trim(),
                    'password': passCtrl.text,
                    'role': role,
                  });
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } catch (e) {
                  if (ctx.mounted) showAdminSnack(ctx, e.toString(), isError: true);
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      if (mounted) showAdminSnack(context, 'Admin user created.');
      await _load();
    }
  }

  Future<void> _testBackup() async {
    try {
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/backup');
      final collections = res.keys.length;
      if (mounted) showAdminSnack(context, 'Backup snapshot ready ($collections keys).');
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const AdminLoadingView(label: 'Loading security logs...');

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              OutlinedButton.icon(
                onPressed: _testBackup,
                icon: const Icon(Icons.cloud_download_outlined, size: 16),
                label: const Text('Snapshot Backup'),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _openCreateUser,
                icon: const Icon(Icons.person_add_rounded, size: 16),
                label: const Text('Add User'),
              ),
            ],
          ),
        ),
        TabBar(
          controller: _tabCtrl,
          indicatorColor: AdminColors.emerald,
          labelColor: AdminColors.emeraldLight,
          unselectedLabelColor: AdminColors.textSecondary,
          tabs: [
            Tab(text: 'Users (${_users.length})'),
            Tab(text: 'Audit (${_auditLogs.length})'),
            Tab(text: 'Logins (${_loginHistory.length})'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              RefreshIndicator(
                onRefresh: _load,
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _users.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final u = _users[idx];
                    return AdminCard(
                      child: Row(
                        children: [
                          if (_error != null && idx == 0)
                            AdminErrorBanner(message: _error!, onRetry: _load),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${u['name'] ?? 'Admin'} (${u['role'] ?? 'manager'})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                Text((u['email'] ?? '').toString(), style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary)),
                              ],
                            ),
                          ),
                          Switch(
                            value: u['isActive'] == true,
                            onChanged: (v) async {
                              await AdminStateScope.of(context).api.patchJson('/api/admin/security/${u['_id']}', {'isActive': v});
                              await _load();
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _auditLogs.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final a = _auditLogs[idx];
                  return AdminCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text((a['summary'] ?? '${a['action']} ${a['resource']}').toString(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text('${a['actorEmail'] ?? ''} • ${formatDate(a['createdAt'])}', style: const TextStyle(fontSize: 11, color: AdminColors.textMuted)),
                      ],
                    ),
                  );
                },
              ),
              ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _loginHistory.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final l = _loginHistory[idx];
                  final ok = l['success'] == true;
                  return AdminCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(ok ? Icons.check_circle_outline : Icons.error_outline, color: ok ? AdminColors.emeraldLight : AdminColors.danger, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${l['email'] ?? ''} • ${l['reason'] ?? ''}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              Text('${l['ip'] ?? ''} • ${formatDate(l['createdAt'])}', style: const TextStyle(fontSize: 11, color: AdminColors.textMuted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
