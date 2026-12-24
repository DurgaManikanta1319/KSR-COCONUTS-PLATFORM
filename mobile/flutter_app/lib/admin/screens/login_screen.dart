import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/admin_api_service.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback? onExitAdmin;

  const LoginScreen({super.key, this.onExitAdmin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();

  late final AnimationController _ambientCtrl;
  late final AnimationController _enterCtrl;

  bool _obscure = true;
  bool _loading = false;
  bool _showServerConfig = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    )..forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_urlCtrl.text.isEmpty) {
      _urlCtrl.text = AdminStateScope.of(context).api.baseUrl;
    }
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    _enterCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Please enter both email and password.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final state = AdminStateScope.of(context);
    try {
      if (_showServerConfig && _urlCtrl.text.trim().isNotEmpty) {
        await state.setBaseUrl(_urlCtrl.text.trim());
      }
      await state.login(email, password);
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AdminStateScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final palette = AdminPalette.of(state.themePreset);

    final fadeAnim = CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOutCubic);
    final slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOutCubic));

    return Scaffold(
      backgroundColor: palette.bg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: widget.onExitAdmin == null
            ? null
            : IconButton(
                onPressed: widget.onExitAdmin,
                icon: const Icon(Icons.arrow_back_rounded),
                tooltip: 'Back to App',
              ),
        title: widget.onExitAdmin == null
            ? null
            : const Text('Back to Storefront', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        actions: [
          PopupMenuButton<AdminThemePreset>(
            tooltip: 'Switch UI Theme',
            icon: Icon(Icons.palette_outlined, color: cs.primary),
            onSelected: state.setThemePreset,
            itemBuilder: (_) => AdminThemePreset.values.map((p) {
              return PopupMenuItem(
                value: p,
                child: Row(
                  children: [
                    Icon(
                      state.themePreset == p ? Icons.check_circle_rounded : Icons.circle_outlined,
                      size: 17,
                      color: state.themePreset == p ? cs.primary : null,
                    ),
                    const SizedBox(width: 8),
                    Text(p.label),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Animated ambient glowing orbs
          AnimatedBuilder(
            animation: _ambientCtrl,
            builder: (context, _) {
              final t = _ambientCtrl.value * 2 * math.pi;
              return Stack(
                children: [
                  Positioned(
                    top: -90 + math.sin(t) * 24,
                    right: -70 + math.cos(t) * 20,
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            cs.primary.withValues(alpha: 0.28),
                            cs.primary.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -110 + math.cos(t) * 22,
                    left: -80 + math.sin(t) * 20,
                    child: Container(
                      width: 320,
                      height: 320,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            cs.secondary.withValues(alpha: 0.20),
                            cs.secondary.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 84, 20, 24),
              child: FadeTransition(
                opacity: fadeAnim,
                child: SlideTransition(
                  position: slideAnim,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: palette.card.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: palette.border, width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: cs.primary.withValues(alpha: 0.14),
                            blurRadius: 36,
                            offset: const Offset(0, 18),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Animated rotating halo + KSR logo crest
                          AnimatedBuilder(
                            animation: _ambientCtrl,
                            builder: (context, _) {
                              final pulse = 1.0 + math.sin(_ambientCtrl.value * 2 * math.pi) * 0.06;
                              return Transform.scale(
                                scale: pulse,
                                child: Container(
                                  width: 78,
                                  height: 78,
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        cs.primary.withValues(alpha: 0.45),
                                        cs.secondary.withValues(alpha: 0.18),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(color: cs.primary.withValues(alpha: 0.65), width: 1.4),
                                    boxShadow: [
                                      BoxShadow(
                                        color: cs.primary.withValues(alpha: 0.28),
                                        blurRadius: 22,
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(19),
                                    child: Image.asset(
                                      'assets/images/logo.jpg',
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Icon(
                                        Icons.admin_panel_settings_rounded,
                                        color: cs.primary,
                                        size: 34,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: cs.primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: cs.primary.withValues(alpha: 0.35)),
                            ),
                            child: Text(
                              'COMMAND CENTER • LIVE',
                              style: TextStyle(
                                color: cs.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'KSR Coconuts Admin',
                            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Manage orders, products, pricing, delivery zones & live store settings',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: palette.textSecondary),
                          ),
                          const SizedBox(height: 24),
                          if (_error != null)
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AdminColors.danger.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AdminColors.danger.withValues(alpha: 0.35)),
                              ),
                              child: Text(
                                _error!,
                                style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 13),
                              ),
                            ),
                          TextField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Admin Email',
                              hintText: 'admin@ksrcoconuts.com',
                              prefixIcon: Icon(Icons.mail_outline_rounded, size: 19),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _passwordCtrl,
                            obscureText: _obscure,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              labelText: 'Password',
                              hintText: '••••••••',
                              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 19),
                              suffixIcon: IconButton(
                                onPressed: () => setState(() => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                  size: 19,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => setState(() => _showServerConfig = !_showServerConfig),
                              icon: const Icon(Icons.dns_outlined, size: 15),
                              label: Text(
                                _showServerConfig ? 'Hide Server URL' : 'Server URL',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                          if (_showServerConfig) ...[
                            TextField(
                              controller: _urlCtrl,
                              keyboardType: TextInputType.url,
                              decoration: InputDecoration(
                                labelText: 'Backend URL',
                                hintText: AdminApiService.defaultBaseUrl,
                                prefixIcon: const Icon(Icons.link_rounded, size: 19),
                                suffixIcon: TextButton(
                                  onPressed: () => _urlCtrl.text = AdminApiService.defaultBaseUrl,
                                  child: const Text('Prod', style: TextStyle(fontSize: 11)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _loading ? null : _submit,
                              icon: _loading
                                  ? SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: cs.onPrimary,
                                      ),
                                    )
                                  : const Icon(Icons.arrow_forward_rounded, size: 18),
                              label: Text(_loading ? 'Signing in...' : 'Sign In to Admin'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
