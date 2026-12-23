import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class ContentScreen extends StatefulWidget {
  const ContentScreen({super.key});

  @override
  State<ContentScreen> createState() => _ContentScreenState();
}

class _ContentScreenState extends State<ContentScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  Map<String, dynamic> _settings = {};
  List<Map<String, dynamic>> _faqs = [];
  List<Map<String, dynamic>> _reviews = [];
  bool _loading = true;
  bool _saving = false;
  String? _error;

  final _waPhoneCtrl = TextEditingController();
  final _waGreetCtrl = TextEditingController();
  final _upiIdCtrl = TextEditingController();
  final _upiPayeeCtrl = TextEditingController();
  final _aboutTitleCtrl = TextEditingController();
  final _aboutStoryCtrl = TextEditingController();
  final _contactPhoneCtrl = TextEditingController();
  final _contactEmailCtrl = TextEditingController();
  final _contactHoursCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _waPhoneCtrl.dispose();
    _waGreetCtrl.dispose();
    _upiIdCtrl.dispose();
    _upiPayeeCtrl.dispose();
    _aboutTitleCtrl.dispose();
    _aboutStoryCtrl.dispose();
    _contactPhoneCtrl.dispose();
    _contactEmailCtrl.dispose();
    _contactHoursCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final api = AdminStateScope.of(context).api;
    try {
      final results = await Future.wait([
        api.getJson('/api/admin/settings'),
        api.getJson('/api/admin/faqs'),
        api.getJson('/api/admin/reviews'),
      ]);
      if (!mounted) return;
      final s = (results[0]['settings'] as Map<String, dynamic>?) ?? {};
      _settings = s;
      _waPhoneCtrl.text = (s['whatsapp']?['phoneNumber'] ?? '').toString();
      _waGreetCtrl.text = (s['whatsapp']?['defaultGreeting'] ?? '').toString();
      _upiIdCtrl.text = (s['upi']?['upiId'] ?? '').toString();
      _upiPayeeCtrl.text = (s['upi']?['payeeName'] ?? '').toString();
      _aboutTitleCtrl.text = (s['aboutUs']?['titleEn'] ?? '').toString();
      _aboutStoryCtrl.text = (s['aboutUs']?['storyEn'] ?? '').toString();
      _contactPhoneCtrl.text = (s['contactInfo']?['phone'] ?? '').toString();
      _contactEmailCtrl.text = (s['contactInfo']?['email'] ?? '').toString();
      _contactHoursCtrl.text = (s['contactInfo']?['hours'] ?? '').toString();

      setState(() {
        _faqs = ((results[1]['items'] as List?) ?? []).cast<Map<String, dynamic>>();
        _reviews = ((results[2]['items'] as List?) ?? []).cast<Map<String, dynamic>>();
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _saving = true);
    try {
      final updated = Map<String, dynamic>.from(_settings);
      updated['whatsapp'] = {
        ...((_settings['whatsapp'] as Map?) ?? {}),
        'phoneNumber': _waPhoneCtrl.text.trim(),
        'defaultGreeting': _waGreetCtrl.text.trim(),
      };
      updated['upi'] = {
        ...((_settings['upi'] as Map?) ?? {}),
        'upiId': _upiIdCtrl.text.trim(),
        'payeeName': _upiPayeeCtrl.text.trim(),
      };
      updated['aboutUs'] = {
        ...((_settings['aboutUs'] as Map?) ?? {}),
        'titleEn': _aboutTitleCtrl.text.trim(),
        'storyEn': _aboutStoryCtrl.text.trim(),
      };
      updated['contactInfo'] = {
        ...((_settings['contactInfo'] as Map?) ?? {}),
        'phone': _contactPhoneCtrl.text.trim(),
        'email': _contactEmailCtrl.text.trim(),
        'hours': _contactHoursCtrl.text.trim(),
      };
      await AdminStateScope.of(context).api.putJson('/api/admin/settings', updated);
      if (mounted) showAdminSnack(context, 'Site content & settings saved.');
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addFaq() async {
    final qCtrl = TextEditingController();
    final aCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add FAQ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: qCtrl, decoration: const InputDecoration(labelText: 'Question (EN) *')),
            const SizedBox(height: 10),
            TextField(controller: aCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Answer (EN) *')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (qCtrl.text.trim().isEmpty || aCtrl.text.trim().isEmpty) return;
              await AdminStateScope.of(context).api.postJson('/api/admin/faqs', {
                'question': {'en': qCtrl.text.trim(), 'te': ''},
                'answer': {'en': aCtrl.text.trim(), 'te': ''},
                'isActive': true,
              });
              if (ctx.mounted) Navigator.pop(ctx, true);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (ok == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const AdminLoadingView(label: 'Loading site content...');

    final themeVal = (_settings['appTheme']?['activeTheme'] ?? 'default').toString();
    final sections = (_settings['homepageSections'] as Map<String, dynamic>?) ?? {};

    return Column(
      children: [
        TabBar(
          controller: _tabCtrl,
          indicatorColor: AdminColors.emerald,
          labelColor: AdminColors.emeraldLight,
          unselectedLabelColor: AdminColors.textSecondary,
          tabs: [
            const Tab(text: 'Settings & Theme'),
            Tab(text: 'FAQs (${_faqs.length})'),
            Tab(text: 'Reviews (${_reviews.length})'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null) AdminErrorBanner(message: _error!, onRetry: _load),
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('App Seasonal Theme', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: ['default', 'winter', 'christmas', 'new_year', 'pongal', 'auto'].contains(themeVal)
                              ? themeVal
                              : 'default',
                          items: const [
                            DropdownMenuItem(value: 'default', child: Text('Default Emerald')),
                            DropdownMenuItem(value: 'auto', child: Text('Auto Seasonal')),
                            DropdownMenuItem(value: 'pongal', child: Text('Pongal / Sankranti')),
                            DropdownMenuItem(value: 'winter', child: Text('Winter')),
                            DropdownMenuItem(value: 'christmas', child: Text('Christmas')),
                            DropdownMenuItem(value: 'new_year', child: Text('New Year')),
                          ],
                          onChanged: (v) {
                            setState(() {
                              _settings['appTheme'] = {'activeTheme': v ?? 'default'};
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('WhatsApp & UPI Details', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 12),
                        TextField(controller: _waPhoneCtrl, decoration: const InputDecoration(labelText: 'WhatsApp Phone')),
                        const SizedBox(height: 10),
                        TextField(controller: _waGreetCtrl, decoration: const InputDecoration(labelText: 'Default Greeting')),
                        const SizedBox(height: 10),
                        TextField(controller: _upiIdCtrl, decoration: const InputDecoration(labelText: 'UPI ID')),
                        const SizedBox(height: 10),
                        TextField(controller: _upiPayeeCtrl, decoration: const InputDecoration(labelText: 'UPI Payee Name')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Homepage Sections', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 6),
                        ...['showProducts', 'showWholesale', 'showDelivery', 'showGallery', 'showReviews', 'showFaq'].map((k) {
                          return SwitchListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(k.replaceFirst('show', 'Show '), style: const TextStyle(fontSize: 13)),
                            value: sections[k] != false,
                            onChanged: (v) {
                              setState(() {
                                _settings['homepageSections'] = {...sections, k: v};
                              });
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('About & Contact Info', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 12),
                        TextField(controller: _aboutTitleCtrl, decoration: const InputDecoration(labelText: 'About Title')),
                        const SizedBox(height: 10),
                        TextField(controller: _aboutStoryCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'About Story')),
                        const SizedBox(height: 10),
                        TextField(controller: _contactPhoneCtrl, decoration: const InputDecoration(labelText: 'Contact Phone')),
                        const SizedBox(height: 10),
                        TextField(controller: _contactEmailCtrl, decoration: const InputDecoration(labelText: 'Contact Email')),
                        const SizedBox(height: 10),
                        TextField(controller: _contactHoursCtrl, decoration: const InputDecoration(labelText: 'Business Hours')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _saving ? null : _saveSettings,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(_saving ? 'Saving...' : 'Save Content Settings'),
                  ),
                ],
              ),
              Scaffold(
                backgroundColor: Colors.transparent,
                floatingActionButton: FloatingActionButton(
                  backgroundColor: AdminColors.emerald,
                  foregroundColor: const Color(0xFF042217),
                  onPressed: _addFaq,
                  child: const Icon(Icons.add_rounded),
                ),
                body: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _faqs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final f = _faqs[idx];
                    return AdminCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text((f['question']?['en'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                const SizedBox(height: 4),
                                Text((f['answer']?['en'] ?? '').toString(), style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary)),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () async {
                              await AdminStateScope.of(context).api.deleteJson('/api/admin/faqs/${f['_id']}');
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
              ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _reviews.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, idx) {
                  final r = _reviews[idx];
                  return AdminCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${r['name'] ?? 'Customer'} • ${r['rating'] ?? 5}★', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                              const SizedBox(height: 4),
                              Text((r['text']?['en'] ?? r['comment'] ?? '').toString(), style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary)),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () async {
                            await AdminStateScope.of(context).api.deleteJson('/api/admin/reviews/${r['_id']}');
                            await _load();
                          },
                          icon: const Icon(Icons.delete_outline_rounded, color: AdminColors.danger),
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
