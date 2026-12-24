import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/admin_api_service.dart';

enum AdminThemePreset {
  emeraldNoir('Emerald Noir', 'Deep forest & emerald'),
  royalGold('Royal Gold', 'Obsidian & warm gold'),
  midnightOcean('Midnight Ocean', 'Deep navy & cyan'),
  cleanDaylight('Clean Daylight', 'Crisp light forest');

  final String label;
  final String subtitle;
  const AdminThemePreset(this.label, this.subtitle);
}

enum AdminLayoutMode {
  hubGrid('Hub Grid', 'Visual bento launcher + quick switch'),
  sidebarDrawer('Sidebar Drawer', 'Classic drawer & side rail'),
  compactDock('Compact Dock', 'Bottom dock + all-tools sheet');

  final String label;
  final String subtitle;
  const AdminLayoutMode(this.label, this.subtitle);
}

enum AdminSection {
  dashboard,
  orders,
  products,
  pricing,
  inventory,
  customers,
  delivery,
  marketing,
  messages,
  notifications,
  festivals,
  gallery,
  invoices,
  payments,
  reports,
  analytics,
  content,
  inquiries,
  maintenance,
  security,
}

class AdminState extends ChangeNotifier {
  static const _kCookieKey = 'ksr_admin_cookie';
  static const _kEmailKey = 'ksr_admin_email';
  static const _kRoleKey = 'ksr_admin_role';
  static const _kBaseUrlKey = 'ksr_admin_base_url';
  static const _kThemeKey = 'ksr_admin_theme_preset';
  static const _kLayoutKey = 'ksr_admin_layout_mode';
  static const _kBiometricKey = 'ksr_admin_biometric';

  late final AdminApiService api;

  bool initialized = false;
  bool authenticated = false;
  bool biometricEnabled = true;
  bool biometricUnlocked = false;
  String adminEmail = '';
  String adminRole = 'admin';
  AdminSection activeSection = AdminSection.dashboard;
  AdminThemePreset themePreset = AdminThemePreset.emeraldNoir;
  AdminLayoutMode layoutMode = AdminLayoutMode.hubGrid;

  AdminState() {
    api = AdminApiService(
      onUnauthorized: () {
        authenticated = false;
        _clearSavedSession();
        notifyListeners();
      },
    );
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUrl = prefs.getString(_kBaseUrlKey);
      if (savedUrl != null && savedUrl.isNotEmpty) {
        api.baseUrl = savedUrl;
      }
      final savedTheme = prefs.getString(_kThemeKey);
      if (savedTheme != null) {
        themePreset = AdminThemePreset.values.firstWhere(
          (e) => e.name == savedTheme,
          orElse: () => AdminThemePreset.emeraldNoir,
        );
      }
      final savedLayout = prefs.getString(_kLayoutKey);
      if (savedLayout != null) {
        layoutMode = AdminLayoutMode.values.firstWhere(
          (e) => e.name == savedLayout,
          orElse: () => AdminLayoutMode.hubGrid,
        );
      }
      biometricEnabled = prefs.getBool(_kBiometricKey) ?? true;
      final cookie = prefs.getString(_kCookieKey);
      final email = prefs.getString(_kEmailKey) ?? '';
      final role = prefs.getString(_kRoleKey) ?? 'admin';

      if (cookie != null && cookie.isNotEmpty) {
        api.sessionCookie = cookie;
        try {
          final me = await api.checkMe();
          if (me != null && me['authenticated'] == true) {
            authenticated = true;
            adminEmail = (me['email'] ?? email).toString();
            adminRole = role;
          } else {
            await _clearSavedSession();
          }
        } catch (_) {
          // Keep session optimistically if network is temporarily unreachable;
          // actual API calls will handle 401 if expired.
          authenticated = true;
          adminEmail = email;
          adminRole = role;
        }
      }
    } finally {
      initialized = true;
      notifyListeners();
    }
  }

  Future<void> setBaseUrl(String url) async {
    final clean = url.trim().replaceAll(RegExp(r'/$'), '');
    api.baseUrl = clean.isEmpty ? AdminApiService.defaultBaseUrl : clean;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kBaseUrlKey, api.baseUrl);
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final res = await api.login(email, password);
    authenticated = true;
    biometricUnlocked = true;
    adminEmail = (res['email'] ?? email).toString();
    adminRole = (res['role'] ?? 'admin').toString();

    final prefs = await SharedPreferences.getInstance();
    if (api.sessionCookie != null) {
      await prefs.setString(_kCookieKey, api.sessionCookie!);
    }
    await prefs.setString(_kEmailKey, adminEmail);
    await prefs.setString(_kRoleKey, adminRole);
    notifyListeners();
  }

  Future<void> logout() async {
    await api.logout();
    authenticated = false;
    biometricUnlocked = false;
    adminEmail = '';
    activeSection = AdminSection.dashboard;
    await _clearSavedSession();
    notifyListeners();
  }

  void unlockWithBiometric() {
    biometricUnlocked = true;
    notifyListeners();
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    biometricEnabled = enabled;
    if (!enabled) biometricUnlocked = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kBiometricKey, enabled);
  }

  Future<void> _clearSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kCookieKey);
    await prefs.remove(_kEmailKey);
    await prefs.remove(_kRoleKey);
  }

  void selectSection(AdminSection section) {
    if (activeSection == section) return;
    activeSection = section;
    notifyListeners();
  }

  Future<void> setThemePreset(AdminThemePreset preset) async {
    if (themePreset == preset) return;
    themePreset = preset;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kThemeKey, preset.name);
  }

  Future<void> setLayoutMode(AdminLayoutMode mode) async {
    if (layoutMode == mode) return;
    layoutMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLayoutKey, mode.name);
  }
}

class AdminStateScope extends InheritedNotifier<AdminState> {
  const AdminStateScope({
    super.key,
    required AdminState state,
    required super.child,
  }) : super(notifier: state);

  static AdminState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AdminStateScope>();
    assert(scope != null, 'AdminStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
