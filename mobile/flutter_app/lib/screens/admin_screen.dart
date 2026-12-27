import 'package:flutter/material.dart';
import '../admin/screens/admin_shell.dart';
import '../admin/screens/login_screen.dart';
import '../admin/state/admin_state.dart';
import '../admin/theme/admin_theme.dart';
import '../services/biometric_service.dart';
import '../services/sound_service.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/shared_widgets.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final AdminState _adminState = AdminState();
  bool _introDone = false;
  bool _secretVerified = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _introDone = true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final appState = AppStateScope.of(context);
    _adminState.api.onMutation = () {
      appState.refreshSiteData();
    };
  }

  @override
  void dispose() {
    _adminState.api.onMutation = null;
    _adminState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void exitAdmin() => Navigator.of(context).pop();

    return AdminStateScope(
      state: _adminState,
      child: AnimatedBuilder(
        animation: _adminState,
        builder: (context, _) {
          final needsBio = _adminState.authenticated &&
              _adminState.biometricEnabled &&
              !_adminState.biometricUnlocked;

          return Theme(
            data: AdminTheme.dark(_adminState.themePreset),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 360),
              child: (!_adminState.initialized || !_introDone)
                  ? _AdminLogoSplash(
                      key: const ValueKey('admin_logo_splash'),
                      preset: _adminState.themePreset,
                    )
                  : !_secretVerified
                      ? _AdminSecretCodeGate(
                          key: const ValueKey('admin_secret_gate'),
                          onVerified: () => setState(() => _secretVerified = true),
                          onExitAdmin: exitAdmin,
                        )
                      : !_adminState.authenticated
                      ? LoginScreen(key: const ValueKey('admin_login'), onExitAdmin: exitAdmin)
                      : needsBio
                          ? _AdminBiometricGate(
                              key: const ValueKey('admin_bio_gate'),
                              adminEmail: _adminState.adminEmail,
                              onUnlocked: _adminState.unlockWithBiometric,
                              onUsePassword: _adminState.logout,
                              onExitAdmin: exitAdmin,
                            )
                          : AdminShell(key: const ValueKey('admin_shell'), onExitAdmin: exitAdmin),
            ),
          );
        },
      ),
    );
  }
}

class _AdminLogoSplash extends StatefulWidget {
  final AdminThemePreset preset;

  const _AdminLogoSplash({super.key, required this.preset});

  @override
  State<_AdminLogoSplash> createState() => _AdminLogoSplashState();
}

class _AdminLogoSplashState extends State<_AdminLogoSplash> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AdminPalette.of(widget.preset);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: palette.bg,
      body: Center(
        child: FadeTransition(
          opacity: CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.88, end: 1.0)
                .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: cs.primary, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: cs.primary.withValues(alpha: 0.35),
                        blurRadius: 28,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Image.asset(
                      'assets/images/logo.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.admin_panel_settings_rounded,
                        color: cs.primary,
                        size: 46,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'KSR COCONUTS',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1.4),
                ),
                const SizedBox(height: 4),
                Text(
                  'ADMIN COMMAND CENTER',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.8,
                    color: cs.primary,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: 120,
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    borderRadius: BorderRadius.circular(99),
                    color: cs.primary,
                    backgroundColor: cs.primary.withValues(alpha: 0.18),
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

class _AdminBiometricGate extends StatefulWidget {
  final String adminEmail;
  final VoidCallback onUnlocked;
  final VoidCallback onUsePassword;
  final VoidCallback onExitAdmin;

  const _AdminBiometricGate({
    super.key,
    required this.adminEmail,
    required this.onUnlocked,
    required this.onUsePassword,
    required this.onExitAdmin,
  });

  @override
  State<_AdminBiometricGate> createState() => _AdminBiometricGateState();
}

class _AdminBiometricGateState extends State<_AdminBiometricGate> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  bool _busy = false;
  String? _statusMsg;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _authenticate() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _statusMsg = null;
    });
    try {
      final canAuth = await BiometricService.canAuthenticate();
      if (!canAuth) {
        widget.onUnlocked();
        return;
      }
      final ok = await BiometricService.authenticate(
        title: 'Unlock KSR Admin Panel',
        subtitle: 'Verify with fingerprint or device lock',
      );
      if (!mounted) return;
      if (ok) {
        widget.onUnlocked();
      } else {
        setState(() => _statusMsg = 'Fingerprint not recognized. Tap to try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          onPressed: widget.onExitAdmin,
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back to App',
        ),
        title: const Text('Back to Storefront', style: TextStyle(fontSize: 15)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/images/logo.jpg',
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Icon(Icons.admin_panel_settings_rounded, size: 54, color: cs.primary),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Admin Fingerprint Lock',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.adminEmail.isEmpty ? 'Verify your identity to continue' : widget.adminEmail,
                  style: TextStyle(fontSize: 13, color: cs.onSurface.withValues(alpha: 0.7)),
                ),
                const SizedBox(height: 28),
                AnimatedBuilder(
                  animation: _pulseCtrl,
                  builder: (context, child) {
                    final scale = 1.0 + (_pulseCtrl.value * 0.08);
                    return Transform.scale(
                      scale: scale,
                      child: InkWell(
                        onTap: _busy ? null : _authenticate,
                        borderRadius: BorderRadius.circular(50),
                        child: Container(
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.primary.withValues(alpha: 0.14),
                            border: Border.all(color: cs.primary, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: cs.primary.withValues(alpha: 0.25 + _pulseCtrl.value * 0.2),
                                blurRadius: 24,
                              ),
                            ],
                          ),
                          child: Icon(Icons.fingerprint_rounded, size: 52, color: cs.primary),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                if (_statusMsg != null)
                  Text(
                    _statusMsg!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AdminColors.warning, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _busy ? null : _authenticate,
                    icon: const Icon(Icons.fingerprint_rounded),
                    label: Text(_busy ? 'Verifying...' : 'Unlock with Fingerprint'),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: widget.onUsePassword,
                  child: const Text('Sign in with Password instead'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminSecretCodeGate extends StatefulWidget {
  final VoidCallback onVerified;
  final VoidCallback onExitAdmin;

  const _AdminSecretCodeGate({
    super.key,
    required this.onVerified,
    required this.onExitAdmin,
  });

  @override
  State<_AdminSecretCodeGate> createState() => _AdminSecretCodeGateState();
}

class _AdminSecretCodeGateState extends State<_AdminSecretCodeGate> {
  static const String _requiredSecretCode = 'KDM1319';
  final _codeCtrl = TextEditingController();
  bool _obscure = true;
  int _attempts = 0;
  DateTime? _lockedUntil;
  String? _error;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  void _verifyCode() {
    final now = DateTime.now();
    if (_lockedUntil != null && now.isBefore(_lockedUntil!)) {
      final secs = _lockedUntil!.difference(now).inSeconds + 1;
      SoundService.error();
      setState(() => _error = 'Too many wrong attempts. Try again in ${secs}s.');
      return;
    }

    if (_codeCtrl.text.trim() == _requiredSecretCode) {
      SoundService.success();
      widget.onVerified();
      return;
    }

    SoundService.error();
    _attempts += 1;
    if (_attempts >= 3) {
      _lockedUntil = now.add(const Duration(seconds: 30));
      _attempts = 0;
      setState(() => _error = 'Invalid secret code. Locked for 30 seconds.');
    } else {
      setState(
        () => _error =
            'Invalid secret code (${3 - _attempts} attempt(s) remaining).',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: widget.onExitAdmin,
        ),
        title: const Text('Admin Access Verification'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: cs.primary.withValues(alpha: 0.45)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: cs.primary.withValues(alpha: 0.16),
                  child: Icon(Icons.vpn_key_rounded, size: 34, color: cs.primary),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Enter Admin Secret Code',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Strictly required before Admin Email & Password sign-in.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _codeCtrl,
                  obscureText: _obscure,
                  textCapitalization: TextCapitalization.characters,
                  onSubmitted: (_) => _verifyCode(),
                  decoration: InputDecoration(
                    labelText: 'Secret Code',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  KsrShakeOnError(
                    errorKey: _error,
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AdminColors.danger,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _verifyCode,
                    icon: const Icon(Icons.verified_user_rounded),
                    label: const Text('Unlock Admin Login'),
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
