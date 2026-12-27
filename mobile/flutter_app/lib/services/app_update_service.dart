import 'package:flutter/material.dart';
import '../models/site_models.dart';
import 'api_service.dart';

/// Compares installed AAB version against the latest released version from
/// MongoDB (`settings.appUpdate`) and pops up an instant update prompt whenever
/// a newer version is published.
class AppUpdateService {
  AppUpdateService._();

  static const String installedVersion = '1.0.5';
  static const int installedBuildNumber = 6;
  static const String installedDisplayVersion = '$installedVersion+$installedBuildNumber';
  static const String applicationId = 'ksrcoconuts.online';

  static String? _promptedVersionKey;
  static bool _dialogOpen = false;

  /// Parses `1.0.5+6` or `1.0.5` into `[major, minor, patch, build]`.
  static List<int> _parseVersionParts(String raw) {
    final cleaned = raw.trim().replaceFirst(RegExp(r'^v', caseSensitive: false), '');
    final plusSplit = cleaned.split('+');
    final semverParts = plusSplit[0].split('.');
    final major = semverParts.isNotEmpty ? int.tryParse(semverParts[0]) ?? 0 : 0;
    final minor = semverParts.length > 1 ? int.tryParse(semverParts[1]) ?? 0 : 0;
    final patch = semverParts.length > 2 ? int.tryParse(semverParts[2]) ?? 0 : 0;
    final build = plusSplit.length > 1 ? int.tryParse(plusSplit[1]) ?? 0 : 0;
    return [major, minor, patch, build];
  }

  /// Returns true when [remoteVersion] is strictly newer than [localVersion].
  static bool isNewerVersion(String remoteVersion, [String localVersion = installedDisplayVersion]) {
    final remote = _parseVersionParts(remoteVersion);
    final local = _parseVersionParts(localVersion);
    for (var i = 0; i < 3; i++) {
      if (remote[i] > local[i]) return true;
      if (remote[i] < local[i]) return false;
    }
    if (remote[3] > 0 && local[3] > 0) {
      return remote[3] > local[3];
    }
    return false;
  }
  

  /// True when an AAB update is available for the currently installed build.
  static bool hasUpdateAvailable(AppUpdateConfig config) {
    if (isNewerVersion(config.latestVersion)) return true;
    return config.enabled && config.forceUpdate;
  }

  /// Instantly opens the Update Available popup when a newer AAB release is
  /// detected from the backend (at most once per remote version per session,
  /// unless [forcePrompt] is true).
  static Future<void> showUpdatePopupIfNeeded(
    BuildContext context,
    AppUpdateConfig config, {
    bool isTelugu = false,
    bool forcePrompt = false,
  }) async {
    if (!hasUpdateAvailable(config)) return;
    if (_dialogOpen) return;

    final key = '${config.latestVersion}|${config.forceUpdate}';
    if (!forcePrompt && _promptedVersionKey == key) return;
    if (!context.mounted) return;

    _promptedVersionKey = key;
    _dialogOpen = true;

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: !config.forceUpdate,
        builder: (ctx) => _AppUpdatePopupDialog(
          config: config,
          isTelugu: isTelugu,
        ),
      );
    } finally {
      _dialogOpen = false;
    }
  }
}

class _AppUpdatePopupDialog extends StatelessWidget {
  final AppUpdateConfig config;
  final bool isTelugu;

  const _AppUpdatePopupDialog({
    required this.config,
    required this.isTelugu,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final title = isTelugu && config.titleTe.isNotEmpty ? config.titleTe : config.titleEn;
    final message = isTelugu && config.messageTe.isNotEmpty ? config.messageTe : config.messageEn;
    final cta = isTelugu && config.ctaTe.isNotEmpty ? config.ctaTe : config.ctaEn;

    return PopScope(
      canPop: !config.forceUpdate,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Container(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: cs.primary.withValues(alpha: 0.45)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        cs.primary,
                        cs.primary.withValues(alpha: 0.78),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          'assets/images/logo.jpg',
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.system_update_rounded,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'APP UPDATE AVAILABLE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'v${AppUpdateService.installedVersion} → v${config.latestVersion}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        message,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: cs.onSurface.withValues(alpha: 0.78),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          if (!config.forceUpdate) ...[
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(isTelugu ? 'తర్వాత' : 'Later'),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                ApiService.openExternalUrl(config.storeUrl);
                                if (!config.forceUpdate) {
                                  Navigator.pop(context);
                                }
                              },
                              icon: const Icon(Icons.download_rounded, size: 18),
                              label: Text(cta),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
