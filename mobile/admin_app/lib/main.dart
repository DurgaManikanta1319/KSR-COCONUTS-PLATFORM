import 'package:flutter/material.dart';
import 'screens/admin_shell.dart';
import 'screens/login_screen.dart';
import 'state/admin_state.dart';
import 'theme/admin_theme.dart';
import 'widgets/admin_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KsrAdminApp());
}

class KsrAdminApp extends StatefulWidget {
  const KsrAdminApp({super.key});

  @override
  State<KsrAdminApp> createState() => _KsrAdminAppState();
}

class _KsrAdminAppState extends State<KsrAdminApp> {
  final AdminState _state = AdminState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminStateScope(
      state: _state,
      child: AnimatedBuilder(
        animation: _state,
        builder: (context, _) {
          return MaterialApp(
            title: 'KSR Coconuts Admin',
            debugShowCheckedModeBanner: false,
            theme: AdminTheme.dark(),
            home: !_state.initialized
                ? const Scaffold(
                    backgroundColor: AdminColors.bg,
                    body: AdminLoadingView(label: 'Checking admin session...'),
                  )
                : _state.authenticated
                    ? const AdminShell()
                    : const LoginScreen(),
          );
        },
      ),
    );
  }
}
