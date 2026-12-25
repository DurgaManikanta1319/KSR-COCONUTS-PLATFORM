import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../widgets/shared_widgets.dart';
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

  // WhatsApp & UPI
  final _waPhoneCtrl = TextEditingController();
  final _waGreetCtrl = TextEditingController();
  final _upiIdCtrl = TextEditingController();
  final _upiPayeeCtrl = TextEditingController();

  // About Us (EN + TE + Founder Image & Badge) & Home Hero Image
  final _heroImgCtrl = TextEditingController();
  final _aboutImgCtrl = TextEditingController();
  final _aboutBadgeEnCtrl = TextEditingController();
  final _aboutBadgeTeCtrl = TextEditingController();
  final _aboutTitleEnCtrl = TextEditingController();
  final _aboutTitleTeCtrl = TextEditingController();
  final _aboutStoryEnCtrl = TextEditingController();
  final _aboutStoryTeCtrl = TextEditingController();

  // Contact Info (EN + TE)
  final _contactPhoneCtrl = TextEditingController();
  final _contactEmailCtrl = TextEditingController();
  final _contactAddrEnCtrl = TextEditingController();
  final _contactAddrTeCtrl = TextEditingController();
  final _contactHoursCtrl = TextEditingController();

  // Announcement Modal
  bool _annEnabled = false;
  final _annTitleEnCtrl = TextEditingController();
  final _annTitleTeCtrl = TextEditingController();
  final _annBodyEnCtrl = TextEditingController();
  final _annBodyTeCtrl = TextEditingController();
  final _annCtaEnCtrl = TextEditingController();
  final _annCtaTeCtrl = TextEditingController();

  // Launch Countdown
  bool _launchEnabled = false;
  bool _launchDismiss = true;
  final _launchDateCtrl = TextEditingController();
  final _launchHeadCtrl = TextEditingController();
  final _launchSubCtrl = TextEditingController();

  // App Update Banner (Play Store / AAB)
  bool _updEnabled = false;
  bool _updForce = false;
  final _updVersionCtrl = TextEditingController();
  final _updTitleEnCtrl = TextEditingController();
  final _updTitleTeCtrl = TextEditingController();
  final _updMsgEnCtrl = TextEditingController();
  final _updMsgTeCtrl = TextEditingController();
  final _updCtaEnCtrl = TextEditingController();
  final _updUrlCtrl = TextEditingController();

  // Team Showcase (PurlyEdit Contributors + QA Testing Core Team)
  final _purlyTitleCtrl = TextEditingController();
  final _purlySubCtrl = TextEditingController();
  final _qaHeadCtrl = TextEditingController();
  final _qaSubCtrl = TextEditingController();
  final _qaTagCtrl = TextEditingController();
  final _qaMottoCtrl = TextEditingController();
  List<Map<String, dynamic>> _purlyMembers = [];
  List<Map<String, dynamic>> _qaMembers = [];

  // Legal Pages
  final _privacyCtrl = TextEditingController();
  final _termsCtrl = TextEditingController();
  final _refundCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 6, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _waPhoneCtrl.dispose();
    _waGreetCtrl.dispose();
    _upiIdCtrl.dispose();
    _upiPayeeCtrl.dispose();
    _heroImgCtrl.dispose();
    _aboutImgCtrl.dispose();
    _aboutBadgeEnCtrl.dispose();
    _aboutBadgeTeCtrl.dispose();
    _aboutTitleEnCtrl.dispose();
    _aboutTitleTeCtrl.dispose();
    _aboutStoryEnCtrl.dispose();
    _aboutStoryTeCtrl.dispose();
    _contactPhoneCtrl.dispose();
    _contactEmailCtrl.dispose();
    _contactAddrEnCtrl.dispose();
    _contactAddrTeCtrl.dispose();
    _contactHoursCtrl.dispose();
    _annTitleEnCtrl.dispose();
    _annTitleTeCtrl.dispose();
    _annBodyEnCtrl.dispose();
    _annBodyTeCtrl.dispose();
    _annCtaEnCtrl.dispose();
    _annCtaTeCtrl.dispose();
    _launchDateCtrl.dispose();
    _launchHeadCtrl.dispose();
    _launchSubCtrl.dispose();
    _updVersionCtrl.dispose();
    _updTitleEnCtrl.dispose();
    _updTitleTeCtrl.dispose();
    _updMsgEnCtrl.dispose();
    _updMsgTeCtrl.dispose();
    _updCtaEnCtrl.dispose();
    _updUrlCtrl.dispose();
    _purlyTitleCtrl.dispose();
    _purlySubCtrl.dispose();
    _qaHeadCtrl.dispose();
    _qaSubCtrl.dispose();
    _qaTagCtrl.dispose();
    _qaMottoCtrl.dispose();
    _privacyCtrl.dispose();
    _termsCtrl.dispose();
    _refundCtrl.dispose();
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

      _heroImgCtrl.text = (s['heroImage'] ?? '').toString();
      _aboutImgCtrl.text = (s['aboutUs']?['founderImage'] ?? '').toString();
      _aboutBadgeEnCtrl.text = (s['aboutUs']?['badgeEn'] ?? 'ETHAKOTA HERITAGE').toString();
      _aboutBadgeTeCtrl.text = (s['aboutUs']?['badgeTe'] ?? 'ఈతకోట వారసత్వం').toString();
      _aboutTitleEnCtrl.text = (s['aboutUs']?['titleEn'] ?? '').toString();
      _aboutTitleTeCtrl.text = (s['aboutUs']?['titleTe'] ?? '').toString();
      _aboutStoryEnCtrl.text = (s['aboutUs']?['storyEn'] ?? '').toString();
      _aboutStoryTeCtrl.text = (s['aboutUs']?['storyTe'] ?? '').toString();

      _contactPhoneCtrl.text = (s['contactInfo']?['phone'] ?? '').toString();
      _contactEmailCtrl.text = (s['contactInfo']?['email'] ?? '').toString();
      _contactAddrEnCtrl.text = (s['contactInfo']?['addressEn'] ?? '').toString();
      _contactAddrTeCtrl.text = (s['contactInfo']?['addressTe'] ?? '').toString();
      _contactHoursCtrl.text = (s['contactInfo']?['hours'] ?? '').toString();

      final ann = (s['announcementModal'] as Map?) ?? {};
      _annEnabled = ann['enabled'] == true;
      _annTitleEnCtrl.text = (ann['titleEn'] ?? '').toString();
      _annTitleTeCtrl.text = (ann['titleTe'] ?? '').toString();
      _annBodyEnCtrl.text = (ann['bodyEn'] ?? '').toString();
      _annBodyTeCtrl.text = (ann['bodyTe'] ?? '').toString();
      _annCtaEnCtrl.text = (ann['ctaEn'] ?? '').toString();
      _annCtaTeCtrl.text = (ann['ctaTe'] ?? '').toString();

      final lc = (s['launchCountdown'] as Map?) ?? {};
      _launchEnabled = lc['enabled'] == true;
      _launchDismiss = lc['allowDismiss'] != false;
      _launchDateCtrl.text = (lc['targetDate'] ?? '').toString();
      _launchHeadCtrl.text = (lc['headlineEn'] ?? '').toString();
      _launchSubCtrl.text = (lc['subtextEn'] ?? '').toString();

      final upd = (s['appUpdate'] as Map?) ?? {};
      _updEnabled = upd['enabled'] == true;
      _updForce = upd['forceUpdate'] == true;
      _updVersionCtrl.text = (upd['latestVersion'] ?? '1.0.4').toString();
      _updTitleEnCtrl.text = (upd['titleEn'] ?? 'New App Update Available!').toString();
      _updTitleTeCtrl.text = (upd['titleTe'] ?? 'కొత్త యాప్ అప్‌డేట్ సిద్ధంగా ఉంది!').toString();
      _updMsgEnCtrl.text = (upd['messageEn'] ?? 'Update to the latest version for new features and faster checkout.').toString();
      _updMsgTeCtrl.text = (upd['messageTe'] ?? '').toString();
      _updCtaEnCtrl.text = (upd['ctaEn'] ?? 'Update Now').toString();
      _updUrlCtrl.text = (upd['storeUrl'] ?? 'https://play.google.com/store/apps/details?id=com.ksrcoconuts.app').toString();

      final team = (s['teamShowcase'] as Map?) ?? {};
      _purlyTitleCtrl.text = (team['purlyTitle'] ?? 'App Contributors – The Team Behind KSR Coconuts App').toString();
      _purlySubCtrl.text = (team['purlySubtitle'] ?? 'PURLY EDIT STUDIO').toString();
      _qaHeadCtrl.text = (team['qaHeading'] ?? 'KSR COCONUTS').toString();
      _qaSubCtrl.text = (team['qaSubheading'] ?? 'APP TESTING & QUALITY ASSURANCE CORE TEAM').toString();
      _qaTagCtrl.text = (team['qaTagline'] ?? 'Testing • Innovation • Quality • Reliability').toString();
      _qaMottoCtrl.text = (team['qaMotto'] ?? 'Every Detail Tested. Every Experience Improved.').toString();
      _purlyMembers = ((team['purlyMembers'] as List?) ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      _qaMembers = ((team['qaMembers'] as List?) ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();

      final legal = (s['legalPages'] as Map?) ?? {};
      _privacyCtrl.text = (legal['privacyPolicy'] ?? '').toString();
      _termsCtrl.text = (legal['termsOfService'] ?? '').toString();
      _refundCtrl.text = (legal['refundPolicy'] ?? '').toString();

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
      updated['heroImage'] = _heroImgCtrl.text.trim();
      updated['aboutUs'] = {
        ...((_settings['aboutUs'] as Map?) ?? {}),
        'founderImage': _aboutImgCtrl.text.trim(),
        'badgeEn': _aboutBadgeEnCtrl.text.trim(),
        'badgeTe': _aboutBadgeTeCtrl.text.trim(),
        'titleEn': _aboutTitleEnCtrl.text.trim(),
        'titleTe': _aboutTitleTeCtrl.text.trim(),
        'storyEn': _aboutStoryEnCtrl.text.trim(),
        'storyTe': _aboutStoryTeCtrl.text.trim(),
      };
      updated['contactInfo'] = {
        ...((_settings['contactInfo'] as Map?) ?? {}),
        'phone': _contactPhoneCtrl.text.trim(),
        'email': _contactEmailCtrl.text.trim(),
        'addressEn': _contactAddrEnCtrl.text.trim(),
        'addressTe': _contactAddrTeCtrl.text.trim(),
        'hours': _contactHoursCtrl.text.trim(),
      };
      updated['announcementModal'] = {
        ...((_settings['announcementModal'] as Map?) ?? {}),
        'enabled': _annEnabled,
        'titleEn': _annTitleEnCtrl.text.trim(),
        'titleTe': _annTitleTeCtrl.text.trim(),
        'bodyEn': _annBodyEnCtrl.text.trim(),
        'bodyTe': _annBodyTeCtrl.text.trim(),
        'ctaEn': _annCtaEnCtrl.text.trim(),
        'ctaTe': _annCtaTeCtrl.text.trim(),
      };
      updated['launchCountdown'] = {
        ...((_settings['launchCountdown'] as Map?) ?? {}),
        'enabled': _launchEnabled,
        'allowDismiss': _launchDismiss,
        'targetDate': _launchDateCtrl.text.trim(),
        'headlineEn': _launchHeadCtrl.text.trim(),
        'subtextEn': _launchSubCtrl.text.trim(),
      };
      updated['appUpdate'] = {
        'enabled': _updEnabled,
        'forceUpdate': _updForce,
        'latestVersion': _updVersionCtrl.text.trim(),
        'titleEn': _updTitleEnCtrl.text.trim(),
        'titleTe': _updTitleTeCtrl.text.trim(),
        'messageEn': _updMsgEnCtrl.text.trim(),
        'messageTe': _updMsgTeCtrl.text.trim(),
        'ctaEn': _updCtaEnCtrl.text.trim(),
        'ctaTe': 'ఇప్పుడే అప్‌డేట్ చేయండి',
        'storeUrl': _updUrlCtrl.text.trim(),
      };
      updated['teamShowcase'] = {
        'purlyTitle': _purlyTitleCtrl.text.trim(),
        'purlySubtitle': _purlySubCtrl.text.trim(),
        'purlyMembers': _purlyMembers,
        'qaHeading': _qaHeadCtrl.text.trim(),
        'qaSubheading': _qaSubCtrl.text.trim(),
        'qaTagline': _qaTagCtrl.text.trim(),
        'qaMotto': _qaMottoCtrl.text.trim(),
        'qaMembers': _qaMembers,
      };
      updated['legalPages'] = {
        'privacyPolicy': _privacyCtrl.text.trim(),
        'termsOfService': _termsCtrl.text.trim(),
        'refundPolicy': _refundCtrl.text.trim(),
      };
      await AdminStateScope.of(context).api.putJson('/api/admin/settings', updated);
      if (mounted) showAdminSnack(context, 'All site content & layout settings saved.');
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openFaqEditor([Map<String, dynamic>? existing]) async {
    final isEdit = existing != null;
    final qEnCtrl = TextEditingController(text: (existing?['question']?['en'] ?? '').toString());
    final qTeCtrl = TextEditingController(text: (existing?['question']?['te'] ?? '').toString());
    final aEnCtrl = TextEditingController(text: (existing?['answer']?['en'] ?? '').toString());
    final aTeCtrl = TextEditingController(text: (existing?['answer']?['te'] ?? '').toString());

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEdit ? 'Edit FAQ' : 'Add FAQ'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: qEnCtrl, decoration: const InputDecoration(labelText: 'Question (EN) *')),
              const SizedBox(height: 10),
              TextField(controller: qTeCtrl, decoration: const InputDecoration(labelText: 'Question (TE)')),
              const SizedBox(height: 10),
              TextField(controller: aEnCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Answer (EN) *')),
              const SizedBox(height: 10),
              TextField(controller: aTeCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Answer (TE)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (qEnCtrl.text.trim().isEmpty || aEnCtrl.text.trim().isEmpty) return;
              final payload = {
                'question': {'en': qEnCtrl.text.trim(), 'te': qTeCtrl.text.trim()},
                'answer': {'en': aEnCtrl.text.trim(), 'te': aTeCtrl.text.trim()},
                'isActive': existing?['isActive'] ?? true,
              };
              final api = AdminStateScope.of(context).api;
              if (isEdit) {
                await api.patchJson('/api/admin/faqs/${existing['_id']}', payload);
              } else {
                await api.postJson('/api/admin/faqs', payload);
              }
              if (ctx.mounted) Navigator.pop(ctx, true);
            },
            child: Text(isEdit ? 'Save' : 'Add'),
          ),
        ],
      ),
    );
    if (ok == true) await _load();
  }

  Future<void> _openReviewEditor([Map<String, dynamic>? existing]) async {
    final isEdit = existing != null;
    final nameCtrl = TextEditingController(text: (existing?['name'] ?? '').toString());
    final roleCtrl = TextEditingController(text: (existing?['role'] ?? 'Customer').toString());
    final textEnCtrl = TextEditingController(text: (existing?['text']?['en'] ?? existing?['comment'] ?? '').toString());
    final textTeCtrl = TextEditingController(text: (existing?['text']?['te'] ?? '').toString());
    int rating = ((existing?['rating'] ?? 5) as num).toInt().clamp(1, 5);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(isEdit ? 'Edit Review' : 'Add Review'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Customer Name *')),
                const SizedBox(height: 10),
                TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Role / Location')),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  initialValue: rating,
                  decoration: const InputDecoration(labelText: 'Rating'),
                  items: [5, 4, 3, 2, 1].map((r) => DropdownMenuItem(value: r, child: Text('$r Stars'))).toList(),
                  onChanged: (v) => setLocal(() => rating = v ?? 5),
                ),
                const SizedBox(height: 10),
                TextField(controller: textEnCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Review Text (EN) *')),
                const SizedBox(height: 10),
                TextField(controller: textTeCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Review Text (TE)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty || textEnCtrl.text.trim().isEmpty) return;
                final payload = {
                  'name': nameCtrl.text.trim(),
                  'role': roleCtrl.text.trim(),
                  'rating': rating,
                  'text': {'en': textEnCtrl.text.trim(), 'te': textTeCtrl.text.trim()},
                  'isActive': existing?['isActive'] ?? true,
                };
                final api = AdminStateScope.of(context).api;
                if (isEdit) {
                  await api.patchJson('/api/admin/reviews/${existing['_id']}', payload);
                } else {
                  await api.postJson('/api/admin/reviews', payload);
                }
                if (ctx.mounted) Navigator.pop(ctx, true);
              },
              child: Text(isEdit ? 'Save' : 'Add'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const AdminLoadingView(label: 'Loading site content...');

    final cs = Theme.of(context).colorScheme;
    final themeVal = (_settings['appTheme']?['activeTheme'] ?? 'default').toString();
    final sections = (_settings['homepageSections'] as Map<String, dynamic>?) ?? {};

    return Column(
      children: [
        TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          indicatorColor: cs.primary,
          labelColor: cs.primary,
          unselectedLabelColor: AdminColors.textSecondary,
          tabs: [
            const Tab(text: 'Home & Layout'),
            const Tab(text: 'About & Contact'),
            const Tab(text: 'Legal'),
            Tab(text: 'FAQs (${_faqs.length})'),
            Tab(text: 'Reviews (${_reviews.length})'),
            const Tab(text: 'Team & QA'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              // TAB 1: Home & Layout + Announcement + Launch Countdown
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null) AdminErrorBanner(message: _error!, onRetry: _load),
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Storefront Seasonal Theme', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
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
                          onChanged: (v) => setState(() => _settings['appTheme'] = {'activeTheme': v ?? 'default'}),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Homepage & App Section Layout', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 6),
                        ...['showProducts', 'showWholesale', 'showDelivery', 'showGallery', 'showReviews', 'showFaq'].map((k) {
                          return SwitchListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(k.replaceFirst('show', 'Show '), style: const TextStyle(fontSize: 13)),
                            value: sections[k] != false,
                            onChanged: (v) => setState(() => _settings['homepageSections'] = {...sections, k: v}),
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
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Announcement Modal', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          value: _annEnabled,
                          onChanged: (v) => setState(() => _annEnabled = v),
                        ),
                        TextField(controller: _annTitleEnCtrl, decoration: const InputDecoration(labelText: 'Title (EN)')),
                        const SizedBox(height: 10),
                        TextField(controller: _annTitleTeCtrl, decoration: const InputDecoration(labelText: 'Title (TE)')),
                        const SizedBox(height: 10),
                        TextField(controller: _annBodyEnCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Body (EN)')),
                        const SizedBox(height: 10),
                        TextField(controller: _annBodyTeCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Body (TE)')),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(child: TextField(controller: _annCtaEnCtrl, decoration: const InputDecoration(labelText: 'CTA (EN)'))),
                            const SizedBox(width: 8),
                            Expanded(child: TextField(controller: _annCtaTeCtrl, decoration: const InputDecoration(labelText: 'CTA (TE)'))),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Launch Countdown Popup', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          value: _launchEnabled,
                          onChanged: (v) => setState(() => _launchEnabled = v),
                        ),
                        SwitchListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Allow Dismiss', style: TextStyle(fontSize: 13)),
                          value: _launchDismiss,
                          onChanged: (v) => setState(() => _launchDismiss = v),
                        ),
                        TextField(controller: _launchDateCtrl, decoration: const InputDecoration(labelText: 'Target ISO Date')),
                        const SizedBox(height: 10),
                        TextField(controller: _launchHeadCtrl, decoration: const InputDecoration(labelText: 'Headline (EN)')),
                        const SizedBox(height: 10),
                        TextField(controller: _launchSubCtrl, decoration: const InputDecoration(labelText: 'Subtext (EN)')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('App Update Banner (Play Store / AAB)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          subtitle: const Text('Show "Update the App" banner on HomeScreen', style: TextStyle(fontSize: 11)),
                          value: _updEnabled,
                          onChanged: (v) => setState(() => _updEnabled = v),
                        ),
                        SwitchListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Force Update (hide dismiss)', style: TextStyle(fontSize: 13)),
                          value: _updForce,
                          onChanged: (v) => setState(() => _updForce = v),
                        ),
                        Row(
                          children: [
                            Expanded(child: TextField(controller: _updVersionCtrl, decoration: const InputDecoration(labelText: 'Latest Version (e.g. 1.0.4)'))),
                            const SizedBox(width: 8),
                            Expanded(child: TextField(controller: _updCtaEnCtrl, decoration: const InputDecoration(labelText: 'Button Text'))),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(controller: _updTitleEnCtrl, decoration: const InputDecoration(labelText: 'Title (EN)')),
                        const SizedBox(height: 10),
                        TextField(controller: _updTitleTeCtrl, decoration: const InputDecoration(labelText: 'Title (TE)')),
                        const SizedBox(height: 10),
                        TextField(controller: _updMsgEnCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Message (EN)')),
                        const SizedBox(height: 10),
                        TextField(controller: _updMsgTeCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Message (TE)')),
                        const SizedBox(height: 10),
                        TextField(controller: _updUrlCtrl, decoration: const InputDecoration(labelText: 'Play Store / APK URL')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _saving ? null : _saveSettings,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(_saving ? 'Saving...' : 'Save Layout & Home Settings'),
                  ),
                ],
              ),

              // TAB 2: About & Contact (EN + TE) + WhatsApp + UPI
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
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
                        const Text('Home Hero Image (MongoDB)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _heroImgCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(labelText: 'Home Hero Image URL / Uploaded Data'),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            if (_heroImgCtrl.text.trim().isNotEmpty) ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: KsrImage(path: _heroImgCtrl.text.trim(), width: 64, height: 48),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final picked = await ImagePicker().pickImage(
                                    source: ImageSource.gallery,
                                    maxWidth: 1400,
                                    imageQuality: 85,
                                  );
                                  if (picked == null) return;
                                  final bytes = await picked.readAsBytes();
                                  setState(() {
                                    _heroImgCtrl.text = 'data:image/jpeg;base64,${base64Encode(bytes)}';
                                  });
                                },
                                icon: const Icon(Icons.photo_library_rounded, size: 18),
                                label: const Text('Swap Hero Image from Device'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const Text('About Us & Farm Story (EN & TE)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 12),
                        TextField(controller: _aboutImgCtrl, decoration: const InputDecoration(labelText: 'Founder / Farm Image URL')),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(child: TextField(controller: _aboutBadgeEnCtrl, decoration: const InputDecoration(labelText: 'Badge (EN)'))),
                            const SizedBox(width: 8),
                            Expanded(child: TextField(controller: _aboutBadgeTeCtrl, decoration: const InputDecoration(labelText: 'Badge (TE)'))),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(controller: _aboutTitleEnCtrl, decoration: const InputDecoration(labelText: 'About Title (EN)')),
                        const SizedBox(height: 10),
                        TextField(controller: _aboutTitleTeCtrl, decoration: const InputDecoration(labelText: 'About Title (TE)')),
                        const SizedBox(height: 10),
                        TextField(controller: _aboutStoryEnCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'About Story (EN)')),
                        const SizedBox(height: 10),
                        TextField(controller: _aboutStoryTeCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'About Story (TE)')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Contact Info (English & Telugu)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 12),
                        TextField(controller: _contactPhoneCtrl, decoration: const InputDecoration(labelText: 'Contact Phone')),
                        const SizedBox(height: 10),
                        TextField(controller: _contactEmailCtrl, decoration: const InputDecoration(labelText: 'Contact Email')),
                        const SizedBox(height: 10),
                        TextField(controller: _contactAddrEnCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Address (EN)')),
                        const SizedBox(height: 10),
                        TextField(controller: _contactAddrTeCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Address (TE)')),
                        const SizedBox(height: 10),
                        TextField(controller: _contactHoursCtrl, decoration: const InputDecoration(labelText: 'Business Hours')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _saving ? null : _saveSettings,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(_saving ? 'Saving...' : 'Save About & Contact'),
                  ),
                ],
              ),

              // TAB 3: Legal Pages
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Legal & Policy Texts', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 12),
                        TextField(controller: _privacyCtrl, maxLines: 5, decoration: const InputDecoration(labelText: 'Privacy Policy')),
                        const SizedBox(height: 12),
                        TextField(controller: _termsCtrl, maxLines: 5, decoration: const InputDecoration(labelText: 'Terms of Service')),
                        const SizedBox(height: 12),
                        TextField(controller: _refundCtrl, maxLines: 5, decoration: const InputDecoration(labelText: 'Refund Policy')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _saving ? null : _saveSettings,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(_saving ? 'Saving...' : 'Save Legal Pages'),
                  ),
                ],
              ),

              // TAB 4: FAQs (Add / Edit / Toggle / Delete)
              Scaffold(
                backgroundColor: Colors.transparent,
                floatingActionButton: FloatingActionButton(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  onPressed: () => _openFaqEditor(),
                  child: const Icon(Icons.add_rounded),
                ),
                body: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                  itemCount: _faqs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final f = _faqs[idx];
                    final id = f['_id'].toString();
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
                          Switch(
                            value: f['isActive'] != false,
                            onChanged: (v) async {
                              await AdminStateScope.of(context).api.patchJson('/api/admin/faqs/$id', {'isActive': v});
                              await _load();
                            },
                          ),
                          IconButton(onPressed: () => _openFaqEditor(f), icon: const Icon(Icons.edit_outlined, size: 19)),
                          IconButton(
                            onPressed: () async {
                              await AdminStateScope.of(context).api.deleteJson('/api/admin/faqs/$id');
                              await _load();
                            },
                            icon: const Icon(Icons.delete_outline_rounded, color: AdminColors.danger, size: 19),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // TAB 5: Reviews (Add / Edit / Toggle / Delete)
              Scaffold(
                backgroundColor: Colors.transparent,
                floatingActionButton: FloatingActionButton(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  onPressed: () => _openReviewEditor(),
                  child: const Icon(Icons.add_rounded),
                ),
                body: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                  itemCount: _reviews.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final r = _reviews[idx];
                    final id = r['_id'].toString();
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
                          Switch(
                            value: r['isActive'] != false,
                            onChanged: (v) async {
                              await AdminStateScope.of(context).api.patchJson('/api/admin/reviews/$id', {'isActive': v});
                              await _load();
                            },
                          ),
                          IconButton(onPressed: () => _openReviewEditor(r), icon: const Icon(Icons.edit_outlined, size: 19)),
                          IconButton(
                            onPressed: () async {
                              await AdminStateScope.of(context).api.deleteJson('/api/admin/reviews/$id');
                              await _load();
                            },
                            icon: const Icon(Icons.delete_outline_rounded, color: AdminColors.danger, size: 19),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // TAB 6: Team & QA Contributors
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  AdminCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text('PurlyEdit App Contributors', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                            ),
                            TextButton.icon(
                              onPressed: () => _openPurlyMemberEditor(),
                              icon: const Icon(Icons.add_rounded, size: 17),
                              label: const Text('Add'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(controller: _purlySubCtrl, decoration: const InputDecoration(labelText: 'Studio Badge')),
                        const SizedBox(height: 10),
                        TextField(controller: _purlyTitleCtrl, decoration: const InputDecoration(labelText: 'Section Title')),
                        const SizedBox(height: 10),
                        ..._purlyMembers.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final m = entry.value;
                          final pUrl = (m['photoUrl'] ?? '').toString();
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              radius: 16,
                              child: pUrl.isNotEmpty
                                  ? ClipOval(child: KsrImage(path: pUrl, width: 32, height: 32, fit: BoxFit.cover))
                                  : Text(((m['name'] ?? 'K').toString())[0].toUpperCase(), style: const TextStyle(fontSize: 12)),
                            ),
                            title: Text((m['name'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            subtitle: Text('${m['role'] ?? ''} ${m['badge'] ?? ''}', style: const TextStyle(fontSize: 11)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, size: 18),
                                  onPressed: () => _openPurlyMemberEditor(idx),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AdminColors.danger),
                                  onPressed: () => setState(() => _purlyMembers.removeAt(idx)),
                                ),
                              ],
                            ),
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
                        Row(
                          children: [
                            const Expanded(
                              child: Text('App Testing & QA Core Team', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                            ),
                            TextButton.icon(
                              onPressed: () => _openQaMemberEditor(),
                              icon: const Icon(Icons.add_rounded, size: 17),
                              label: const Text('Add'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(controller: _qaHeadCtrl, decoration: const InputDecoration(labelText: 'Official Heading')),
                        const SizedBox(height: 10),
                        TextField(controller: _qaSubCtrl, decoration: const InputDecoration(labelText: 'Team Subheading')),
                        const SizedBox(height: 10),
                        TextField(controller: _qaTagCtrl, decoration: const InputDecoration(labelText: 'Tagline')),
                        const SizedBox(height: 10),
                        TextField(controller: _qaMottoCtrl, decoration: const InputDecoration(labelText: 'Team Motto')),
                        const SizedBox(height: 10),
                        ..._qaMembers.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final m = entry.value;
                          final pUrl = (m['photoUrl'] ?? '').toString();
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              radius: 16,
                              child: pUrl.isNotEmpty
                                  ? ClipOval(child: KsrImage(path: pUrl, width: 32, height: 32, fit: BoxFit.cover))
                                  : Text('${idx + 1}', style: const TextStyle(fontSize: 12)),
                            ),
                            title: Text('${idx + 1}. ${m['name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            subtitle: Text('${m['badge'] ?? ''} • ${m['role'] ?? ''}', style: const TextStyle(fontSize: 11)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, size: 18),
                                  onPressed: () => _openQaMemberEditor(idx),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AdminColors.danger),
                                  onPressed: () => setState(() => _qaMembers.removeAt(idx)),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _saving ? null : _saveSettings,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(_saving ? 'Saving...' : 'Save Team & Contributors'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openPurlyMemberEditor([int? idx]) async {
    final existing = idx != null ? _purlyMembers[idx] : null;
    final nameCtrl = TextEditingController(text: (existing?['name'] ?? '').toString());
    final roleCtrl = TextEditingController(text: (existing?['role'] ?? '').toString());
    final badgeCtrl = TextEditingController(text: (existing?['badge'] ?? '').toString());
    final bioCtrl = TextEditingController(text: (existing?['bio'] ?? '').toString());
    final photoCtrl = TextEditingController(text: (existing?['photoUrl'] ?? '').toString());

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(idx == null ? 'Add PurlyEdit Contributor' : 'Edit Contributor'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name *')),
              const SizedBox(height: 10),
              TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Role / Designation')),
              const SizedBox(height: 10),
              TextField(controller: badgeCtrl, decoration: const InputDecoration(labelText: 'Badge')),
              const SizedBox(height: 10),
              TextField(controller: photoCtrl, decoration: const InputDecoration(labelText: 'Photo URL (optional)')),
              const SizedBox(height: 10),
              TextField(controller: bioCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Bio')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final item = {
        'name': nameCtrl.text.trim(),
        'role': roleCtrl.text.trim(),
        'badge': badgeCtrl.text.trim(),
        'bio': bioCtrl.text.trim(),
        'photoUrl': photoCtrl.text.trim(),
      };
      setState(() {
        if (idx != null) {
          _purlyMembers[idx] = item;
        } else {
          _purlyMembers.add(item);
        }
      });
    }
  }

  Future<void> _openQaMemberEditor([int? idx]) async {
    final existing = idx != null ? _qaMembers[idx] : null;
    final nameCtrl = TextEditingController(text: (existing?['name'] ?? '').toString());
    final badgeCtrl = TextEditingController(text: (existing?['badge'] ?? '').toString());
    final roleCtrl = TextEditingController(text: (existing?['role'] ?? '').toString());
    final descCtrl = TextEditingController(text: (existing?['description'] ?? '').toString());
    final photoCtrl = TextEditingController(text: (existing?['photoUrl'] ?? '').toString());

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(idx == null ? 'Add QA Team Member' : 'Edit QA Member'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name *')),
              const SizedBox(height: 10),
              TextField(controller: badgeCtrl, decoration: const InputDecoration(labelText: 'Badge (e.g. Senior Member)')),
              const SizedBox(height: 10),
              TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Designation / Role *')),
              const SizedBox(height: 10),
              TextField(controller: photoCtrl, decoration: const InputDecoration(labelText: 'Photo URL (optional)')),
              const SizedBox(height: 10),
              TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Responsibilities')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final item = {
        'name': nameCtrl.text.trim(),
        'badge': badgeCtrl.text.trim(),
        'role': roleCtrl.text.trim(),
        'description': descCtrl.text.trim(),
        'photoUrl': photoCtrl.text.trim(),
      };
      setState(() {
        if (idx != null) {
          _qaMembers[idx] = item;
        } else {
          _qaMembers.add(item);
        }
      });
    }
  }
}
