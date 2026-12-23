import 'package:flutter/material.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/admin_widgets.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  Map<String, dynamic> _settings = {};
  bool _loading = true;
  bool _saving = false;
  String? _error;

  bool _maintEnabled = false;
  String _maintMode = 'banner';
  final _maintTitleCtrl = TextEditingController();
  final _maintMsgCtrl = TextEditingController();
  final _maintEtaCtrl = TextEditingController();

  bool _morningEnabled = false;
  final _morningStartCtrl = TextEditingController();
  final _morningEndCtrl = TextEditingController();
  final _morningTitleCtrl = TextEditingController();
  final _morningMsgCtrl = TextEditingController();

  bool _nightEnabled = false;
  final _nightStartCtrl = TextEditingController();
  final _nightEndCtrl = TextEditingController();
  final _nightTitleCtrl = TextEditingController();
  final _nightMsgCtrl = TextEditingController();

  bool _purlyEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _maintTitleCtrl.dispose();
    _maintMsgCtrl.dispose();
    _maintEtaCtrl.dispose();
    _morningStartCtrl.dispose();
    _morningEndCtrl.dispose();
    _morningTitleCtrl.dispose();
    _morningMsgCtrl.dispose();
    _nightStartCtrl.dispose();
    _nightEndCtrl.dispose();
    _nightTitleCtrl.dispose();
    _nightMsgCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await AdminStateScope.of(context).api.getJson('/api/admin/settings');
      final s = (res['settings'] as Map<String, dynamic>?) ?? {};
      _settings = s;
      final maint = (s['maintenanceBanner'] as Map?) ?? {};
      final morning = (s['morningBanner'] as Map?) ?? {};
      final night = (s['nightBanner'] as Map?) ?? {};

      _maintEnabled = maint['enabled'] == true;
      _maintMode = (maint['mode'] ?? 'banner').toString();
      _maintTitleCtrl.text = (maint['titleEn'] ?? '').toString();
      _maintMsgCtrl.text = (maint['messageEn'] ?? '').toString();
      _maintEtaCtrl.text = (maint['etaText'] ?? '').toString();

      _morningEnabled = morning['enabled'] == true;
      _morningStartCtrl.text = (morning['startTime'] ?? '06:00').toString();
      _morningEndCtrl.text = (morning['endTime'] ?? '10:00').toString();
      _morningTitleCtrl.text = (morning['titleEn'] ?? '').toString();
      _morningMsgCtrl.text = (morning['messageEn'] ?? '').toString();

      _nightEnabled = night['enabled'] == true;
      _nightStartCtrl.text = (night['startTime'] ?? '20:00').toString();
      _nightEndCtrl.text = (night['endTime'] ?? '23:59').toString();
      _nightTitleCtrl.text = (night['titleEn'] ?? '').toString();
      _nightMsgCtrl.text = (night['messageEn'] ?? '').toString();

      _purlyEnabled = s['purlyEditPopup']?['enabled'] == true;
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final payload = Map<String, dynamic>.from(_settings);
      payload['maintenanceBanner'] = {
        ...((_settings['maintenanceBanner'] as Map?) ?? {}),
        'enabled': _maintEnabled,
        'mode': _maintMode,
        'titleEn': _maintTitleCtrl.text.trim(),
        'messageEn': _maintMsgCtrl.text.trim(),
        'etaText': _maintEtaCtrl.text.trim(),
      };
      payload['morningBanner'] = {
        ...((_settings['morningBanner'] as Map?) ?? {}),
        'enabled': _morningEnabled,
        'startTime': _morningStartCtrl.text.trim(),
        'endTime': _morningEndCtrl.text.trim(),
        'titleEn': _morningTitleCtrl.text.trim(),
        'messageEn': _morningMsgCtrl.text.trim(),
      };
      payload['nightBanner'] = {
        ...((_settings['nightBanner'] as Map?) ?? {}),
        'enabled': _nightEnabled,
        'startTime': _nightStartCtrl.text.trim(),
        'endTime': _nightEndCtrl.text.trim(),
        'titleEn': _nightTitleCtrl.text.trim(),
        'messageEn': _nightMsgCtrl.text.trim(),
      };
      payload['purlyEditPopup'] = {'enabled': _purlyEnabled};

      await AdminStateScope.of(context).api.putJson('/api/admin/settings', payload);
      if (mounted) showAdminSnack(context, 'Maintenance & banner timings saved.');
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const AdminLoadingView(label: 'Loading maintenance settings...');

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
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Maintenance Banner', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  value: _maintEnabled,
                  onChanged: (v) => setState(() => _maintEnabled = v),
                ),
                DropdownButtonFormField<String>(
                  initialValue: ['fullpage', 'banner', 'modal'].contains(_maintMode) ? _maintMode : 'banner',
                  decoration: const InputDecoration(labelText: 'Display Mode'),
                  items: const [
                    DropdownMenuItem(value: 'banner', child: Text('Top Banner')),
                    DropdownMenuItem(value: 'modal', child: Text('Popup Modal')),
                    DropdownMenuItem(value: 'fullpage', child: Text('Full Page Lock')),
                  ],
                  onChanged: (v) => setState(() => _maintMode = v ?? 'banner'),
                ),
                const SizedBox(height: 10),
                TextField(controller: _maintTitleCtrl, decoration: const InputDecoration(labelText: 'Title')),
                const SizedBox(height: 10),
                TextField(controller: _maintMsgCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Message')),
                const SizedBox(height: 10),
                TextField(controller: _maintEtaCtrl, decoration: const InputDecoration(labelText: 'ETA Text')),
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
                  title: const Text('Morning Harvest Banner', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  value: _morningEnabled,
                  onChanged: (v) => setState(() => _morningEnabled = v),
                ),
                Row(
                  children: [
                    Expanded(child: TextField(controller: _morningStartCtrl, decoration: const InputDecoration(labelText: 'Start (HH:MM)'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: _morningEndCtrl, decoration: const InputDecoration(labelText: 'End (HH:MM)'))),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(controller: _morningTitleCtrl, decoration: const InputDecoration(labelText: 'Title')),
                const SizedBox(height: 10),
                TextField(controller: _morningMsgCtrl, decoration: const InputDecoration(labelText: 'Message')),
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
                  title: const Text('Night Closure Banner', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  value: _nightEnabled,
                  onChanged: (v) => setState(() => _nightEnabled = v),
                ),
                Row(
                  children: [
                    Expanded(child: TextField(controller: _nightStartCtrl, decoration: const InputDecoration(labelText: 'Start (HH:MM)'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: _nightEndCtrl, decoration: const InputDecoration(labelText: 'End (HH:MM)'))),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(controller: _nightTitleCtrl, decoration: const InputDecoration(labelText: 'Title')),
                const SizedBox(height: 10),
                TextField(controller: _nightMsgCtrl, decoration: const InputDecoration(labelText: 'Message')),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AdminCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Purly Edit Popup', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              subtitle: const Text('Show agency credit popup in mobile app', style: TextStyle(fontSize: 12, color: AdminColors.textSecondary)),
              value: _purlyEnabled,
              onChanged: (v) => setState(() => _purlyEnabled = v),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.save_rounded),
            label: Text(_saving ? 'Saving...' : 'Save Maintenance & Timings'),
          ),
        ],
      ),
    );
  }
}
