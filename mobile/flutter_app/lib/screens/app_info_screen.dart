import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/app_update_service.dart';
import '../widgets/shared_widgets.dart';

class _ReleaseEntry {
  final String version;
  final String buildCode;
  final String date;
  final String badge;
  final String title;
  final List<String> highlights;

  const _ReleaseEntry({
    required this.version,
    required this.buildCode,
    required this.date,
    required this.badge,
    required this.title,
    required this.highlights,
  });
}

const List<_ReleaseEntry> _releaseHistory = [
  _ReleaseEntry(
    version: '1.0.7',
    buildCode: 'Build 8',
    date: '01 Jan 2027',
    badge: 'CURRENT',
    title: 'Google Play Policy Compliance & Instant Notification OTP',
    highlights: [
      'Removed restricted SEND_SMS and CALL_PHONE permissions for full Google Play compliance.',
      'Switched OTP delivery to instant push notifications and direct dialer intent.',
      'Includes full KSR Buddy Theme, Help Center, Hindi/Telugu/English, Coins & Referrals.',
    ],
  ),
  _ReleaseEntry(
    version: '1.0.6',
    buildCode: 'Build 7',
    date: '31 Dec 2026',
    badge: 'RELEASE',
    title: 'New Year 2027 Launch Edition, Cloudinary CDN & Performance',
    highlights: [
      'Optimized image delivery via Cloudinary CDN and 60s live sync for ultra-fast loading.',
      'Ready for New Year 2027 Midnight Celebration Countdown & confetti reveal.',
      'Includes full KSR Buddy Theme, Help Center, Hindi/Telugu/English, Coins & Referrals.',
    ],
  ),
  _ReleaseEntry(
    version: '1.0.5',
    buildCode: 'Build 6',
    date: '27 Dec 2026',
    badge: 'RELEASE',
    title: 'KSR Buddy Theme, Help Center, Coins & Hindi Support',
    highlights: [
      'Introduced KSR Buddy Theme (Light & Dark Palm), 29 Buddy SVGs, Plus Jakarta Sans Bold, and tap SFX.',
      'Added Buddy Settings, Buddy Help Center (Call, WhatsApp & Feedback Form), and Permanent Account Deletion.',
      'Added English, Telugu & Hindi 3-language dropdown, Buddy Coins, and WhatsApp Referral Rewards.',
      'Added 5-step Buddy App Tour, Cashfree Gateway, Android Launcher Shortcuts, and strict KDM1319 Admin gate.',
    ],
  ),
  _ReleaseEntry(
    version: '1.0.4',
    buildCode: 'Build 5',
    date: '25 Dec 2026',
    badge: 'RELEASE',
    title: 'Smart Delivery Rules, Notification Preview & Direct Media Upload',
    highlights: [
      'Added Android Notification Shade Preview before pushing or scheduling alerts in Admin Panel.',
      'Updated delivery zones with Minimum Order (50 / 800 pcs), ₹2 & ₹3 per-piece charges, 1-day advance rules, and Show in App ON/OFF toggle.',
      'Added direct device photo upload (compressed JPEG saved to MongoDB) for Products and Orchard Gallery.',
      'Added App Info & Release History page with instant AAB Update Checker.',
    ],
  ),
  _ReleaseEntry(
    version: '1.0.3',
    buildCode: 'Build 4',
    date: '24 Dec 2026',
    badge: 'RELEASE',
    title: 'Integrated Admin Command Center, Message Library & Team Showcase',
    highlights: [
      'Integrated full Admin Panel directly inside the Flutter app with fingerprint lock support.',
      'Added 11-category Message Library & Auto-Alerts with MongoDB storage and scheduled pushes.',
      'Added App Contributors (PurlyEdit Studio) and App Testing & QA Core Team showcase.',
      'Added Home Screen App Update Banner and instant backend warm-up sync.',
    ],
  ),
  _ReleaseEntry(
    version: '1.0.2',
    buildCode: 'Build 3',
    date: '23 Dec 2026',
    badge: 'CLOSED TESTING',
    title: 'Security Hardening, Biometric Auth & FCM Push Notifications',
    highlights: [
      'Implemented strict SIM OTP verification with 3-attempt lockout and UPI payment guard.',
      'Added Biometric / Fingerprint lock screen and 48-hour inactivity auto-logout.',
      'Enabled Firebase Cloud Messaging (FCM) background push notifications and live MongoDB sync.',
    ],
  ),
  _ReleaseEntry(
    version: '1.0.1',
    buildCode: 'Build 2',
    date: '18 Dec 2026',
    badge: 'CLOSED TESTING',
    title: 'PurlyEdit Studio Credits & Testing Refinements',
    highlights: [
      'Added PurlyEdit Studio popup and admin toggle controls.',
      'Improved checkout flow, WhatsApp booking formatting, and UI responsiveness.',
    ],
  ),
  _ReleaseEntry(
    version: '1.0.0',
    buildCode: 'Build 1',
    date: '16 Dec 2026',
    badge: 'INITIAL LAUNCH',
    title: 'Initial Closed Testing Release',
    highlights: [
      'Launched KSR Coconuts™ mobile storefront with bilingual English & Telugu support.',
      'Added Market catalog, Cart & UPI checkout, Bulk Orders, Orchard Gallery, and Delivery Estimator.',
    ],
  ),
];

class AppInfoScreen extends StatefulWidget {
  const AppInfoScreen({super.key});

  @override
  State<AppInfoScreen> createState() => _AppInfoScreenState();
}

class _AppInfoScreenState extends State<AppInfoScreen> {
  bool _checking = false;
  String? _statusMessage;

  Future<void> _handleCheckUpdates() async {
    final state = AppStateScope.of(context);
    setState(() {
      _checking = true;
      _statusMessage = null;
    });
    await state.refreshSiteData();
    if (!mounted) return;
    final updateCfg = state.siteData.settings.appUpdate;
    final hasUpdate = AppUpdateService.hasUpdateAvailable(updateCfg);
    setState(() {
      _checking = false;
      _statusMessage = hasUpdate
          ? 'New update v${updateCfg.latestVersion} is available!'
          : 'You are on the latest version (v${AppUpdateService.installedDisplayVersion}).';
    });
    if (hasUpdate) {
      await AppUpdateService.showUpdatePopupIfNeeded(
        context,
        updateCfg,
        isTelugu: state.language == 'te',
        forcePrompt: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final data = state.siteData;
    final updateCfg = data.settings.appUpdate;
    final hasUpdate = AppUpdateService.hasUpdateAvailable(updateCfg);

    return Scaffold(
      appBar: AppBar(
        title: Text(state.t('App Info & Updates', 'యాప్ సమాచారం & అప్‌డేట్లు')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // App Identity Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  cs.primary.withValues(alpha: 0.16),
                  cs.secondary.withValues(alpha: 0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: cs.primary.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/logo.jpg',
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('KSR Coconuts™', style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 3),
                          Text(
                            'Version ${AppUpdateService.installedVersion} (${AppUpdateService.installedBuildNumber})',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.primary),
                          ),
                          Text(
                            'Package: ${AppUpdateService.applicationId}',
                            style: TextStyle(fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.68)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _checking ? null : _handleCheckUpdates,
                    icon: _checking
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.system_update_rounded, size: 18),
                    label: Text(_checking ? 'Checking for Updates...' : 'Check for Updates'),
                  ),
                ),
                if (_statusMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _statusMessage!,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: hasUpdate ? cs.secondary : cs.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),

          if (hasUpdate) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cs.secondary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: cs.secondary.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.new_releases_rounded, color: cs.secondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'New Version v${updateCfg.latestVersion} Ready',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                        ),
                        Text(
                          updateCfg.messageEn,
                          style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.75)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => ApiService.openExternalUrl(updateCfg.storeUrl),
                    child: const Text('Update'),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 22),
          Text(
            state.t("What's New & Version History", 'కొత్త ఫీచర్లు & వెర్షన్ చరిత్ర'),
            style: tt.titleLarge,
          ),
          const SizedBox(height: 10),
          ..._releaseHistory.map((rel) {
            final isCurrent = rel.version == AppUpdateService.installedVersion;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isCurrent ? cs.primary.withValues(alpha: 0.5) : cs.outline,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? cs.primary.withValues(alpha: 0.16)
                              : cs.onSurface.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'v${rel.version} • ${rel.buildCode}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: isCurrent ? cs.primary : cs.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        rel.date,
                        style: TextStyle(fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.6)),
                      ),
                      const Spacer(),
                      Text(
                        rel.badge,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: isCurrent ? cs.primary : cs.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    rel.title,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  ...rel.highlights.map(
                    (h) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800)),
                          Expanded(
                            child: Text(
                              h,
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.38,
                                color: cs.onSurface.withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cs.outline),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.cloud_done_outlined),
                  title: const Text('Live Data Sync'),
                  subtitle: Text('${state.api.baseUrl} (${data.source})'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.code_rounded),
                  title: const Text('Built By'),
                  subtitle: const Text('PurlyEdit Studio • K. Manikanta & Team'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.support_agent_rounded),
                  title: const Text('Farm Support'),
                  subtitle: Text('${data.settings.contactPhone} • ${data.settings.contactEmail}'),
                  onTap: () => ApiService.callPhone(data.settings.contactPhone),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
