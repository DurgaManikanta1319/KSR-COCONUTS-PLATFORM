import 'package:flutter/material.dart';
import '../services/admin_api_service.dart';
import '../state/admin_state.dart';
import '../theme/admin_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool _showServerConfig = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_urlCtrl.text.isEmpty) {
      _urlCtrl.text = AdminStateScope.of(context).api.baseUrl;
    }
  }

  @override
  void dispose() {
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
    return Scaffold(
      backgroundColor: AdminColors.bg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: AdminColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 32,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AdminColors.emeraldSoft,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AdminColors.emerald.withValues(alpha: 0.35)),
                    ),
                    child: const Icon(Icons.park_rounded, color: AdminColors.emeraldLight, size: 30),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'KSR Coconuts Admin',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Sign in to manage orders, products, delivery zones, invoices & settings',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AdminColors.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  if (_error != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AdminColors.danger.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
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
                  const SizedBox(height: 10),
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
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF042217)),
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
    );
  }
}
