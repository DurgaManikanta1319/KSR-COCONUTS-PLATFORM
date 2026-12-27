import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/hindi_translations.dart';
import '../data/seed_data.dart';
import '../models/site_models.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import '../services/sound_service.dart';

class AppState extends ChangeNotifier {
  final ApiService api = ApiService();

  SiteData _siteData = SeedData.defaultSiteData();
  SiteData get siteData => _siteData;

  String _language = 'en';
  String get language => _language;
  bool get isTelugu => _language == 'te';
  bool get isHindi => _language == 'hi';
  String get languageLabel => switch (_language) {
        'te' => 'తెలుగు',
        'hi' => 'हिंदी',
        _ => 'EN',
      };

  bool _isDark = false;
  bool get isDark => _isDark;

  bool _soundEffectsEnabled = true;
  bool get soundEffectsEnabled => _soundEffectsEnabled;

  bool _buddyVoiceEnabled = true;
  bool get buddyVoiceEnabled => _buddyVoiceEnabled;

  bool _acceptedPolicies = false;
  bool get acceptedPolicies => _acceptedPolicies;

  bool _hasSeenOnboarding = false;
  bool get hasSeenOnboarding => _hasSeenOnboarding;

  String _appliedCoupon = '';
  String get appliedCoupon => _appliedCoupon;

  bool _notifyHarvest = true;
  bool get notifyHarvest => _notifyHarvest;

  bool _notifyOffers = true;
  bool get notifyOffers => _notifyOffers;

  bool _notifyOrders = true;
  bool get notifyOrders => _notifyOrders;

  final Set<String> _favoriteSlugs = {};
  Set<String> get favoriteSlugs => Set.unmodifiable(_favoriteSlugs);
  bool isFavorite(String slug) => _favoriteSlugs.contains(slug);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int _tabIndex = 0;
  int get tabIndex => _tabIndex;

  final Map<String, CartItem> _cart = {};
  List<CartItem> get cartItems => _cart.values.toList();

  String _selectedZoneKey = 'local';
  String get selectedZoneKey => _selectedZoneKey;

  String _customerName = '';
  String get customerName => _customerName;

  String _customerPhone = '';
  String get customerPhone => _customerPhone;

  String _customerAddress = '';
  String get customerAddress => _customerAddress;

  int _coinsBalance = 0;
  int get coinsBalance => _coinsBalance;

  String _referralCode = '';
  String get referralCode => _referralCode;

  String _referredBy = '';
  String get referredBy => _referredBy;

  bool _useCoinsAtCheckout = false;
  bool get useCoinsAtCheckout => _useCoinsAtCheckout;

  bool _hasRatedApp = false;
  bool get hasRatedApp => _hasRatedApp;

  static const Duration sessionInactivityLimit = Duration(hours: 48);

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  bool _isOtpVerified = false;
  bool get isOtpVerified => _isOtpVerified;

  bool _biometricEnabled = true;
  bool get biometricEnabled => _biometricEnabled;

  bool _sessionUnlocked = false;
  bool get sessionUnlocked => _sessionUnlocked;

  bool get needsBiometricUnlock =>
      _isLoggedIn && _biometricEnabled && !_sessionUnlocked;

  DateTime? _lastActiveAt;
  DateTime? get lastActiveAt => _lastActiveAt;

  final List<OrderRecord> _orders = [];
  List<OrderRecord> get orders => List.unmodifiable(_orders);

  final Set<String> _seenNotifIds = {};
  final Set<String> _readNotifIds = {};
  final Set<String> _dismissedNotifIds = {};
  final List<AppNotification> _localNotifications = [];
  AppNotification? _pendingPopupNotification;
  AppNotification? get pendingPopupNotification => _pendingPopupNotification;

  void clearPendingPopupNotification() {
    _pendingPopupNotification = null;
    notifyListeners();
  }

  List<AppNotification> get appNotifications => [
        ..._localNotifications,
        ..._siteData.notifications.where((n) => n.target == 'all' || n.target == 'app'),
      ].where((n) => !_dismissedNotifIds.contains(n.id)).toList();

  void _triggerUserAutoAlert({
    required String idPrefix,
    required String title,
    required String body,
    String type = 'general',
  }) {
    final now = DateTime.now();
    final id = '${idPrefix}_${now.millisecondsSinceEpoch}';
    _localNotifications.insert(
      0,
      AppNotification(
        id: id,
        title: title,
        message: body,
        target: 'app',
        type: type,
        createdAt: now,
      ),
    );
    if (_localNotifications.length > 20) {
      _localNotifications.removeRange(20, _localNotifications.length);
    }
    notifyListeners();
    unawaited(
      NotificationService.showInstantNotification(
        id: id.hashCode & 0x7fffffff,
        title: title,
        body: body,
        payload: type,
      ),
    );
  }

  void _sendLoginWelcomeAlert() {
    final greetingName = _customerName.isNotEmpty ? _customerName : 'Friend';
    _triggerUserAutoAlert(
      idPrefix: 'login_welcome',
      title: 'Welcome to KSR Coconuts™! 🥥🌴',
      body:
          'Hi $greetingName, you are logged in now! Explore today\'s fresh tender coconuts, cold-pressed oil & farm-direct offers.',
      type: 'general',
    );
  }

  int get unreadNotificationCount =>
      appNotifications.where((n) => !_readNotifIds.contains(n.id)).length;

  AppState() {
    // Start MongoDB/backend sync immediately on app launch in parallel with prefs & splash video.
    unawaited(refreshSiteData());
    _startSyncTimer();
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _language = prefs.getString('ksr_lang') ?? 'en';
    _isDark = prefs.getBool('ksr_dark') ?? false;
    _soundEffectsEnabled = prefs.getBool('ksr_sfx_enabled') ?? true;
    SoundService.enabled = _soundEffectsEnabled;
    _buddyVoiceEnabled = prefs.getBool('ksr_buddy_voice') ?? true;
    SoundService.voiceEnabled = _buddyVoiceEnabled;
    _acceptedPolicies = prefs.getBool('ksr_policies_accepted') ?? false;
    _hasSeenOnboarding = prefs.getBool('ksr_seen_onboarding') ?? false;
    _notifyHarvest = prefs.getBool('ksr_notif_harvest') ?? true;
    _notifyOffers = prefs.getBool('ksr_notif_offers') ?? true;
    _notifyOrders = prefs.getBool('ksr_notif_orders') ?? true;
    _seenNotifIds
      ..clear()
      ..addAll(prefs.getStringList('ksr_seen_notif_ids') ?? []);
    _readNotifIds
      ..clear()
      ..addAll(prefs.getStringList('ksr_read_notif_ids') ?? []);
    _dismissedNotifIds
      ..clear()
      ..addAll(prefs.getStringList('ksr_dismissed_notif_ids') ?? []);
    unawaited(NotificationService.init());
    unawaited(
      NotificationService.initFcm(
        onToken: (token) => api.registerFcmToken(
          token: token,
          phone: _customerPhone,
        ),
      ),
    );
    final favs = prefs.getStringList('ksr_favorites') ?? [];
    _favoriteSlugs
      ..clear()
      ..addAll(favs);
    final savedUrl = prefs.getString('ksr_api_url');
    if (savedUrl != null && savedUrl.isNotEmpty && savedUrl != api.baseUrl) {
      api.baseUrl = savedUrl;
      unawaited(refreshSiteData(force: true));
    }
    final cachedSiteJson = prefs.getString('ksr_cached_site_data');
    if (cachedSiteJson != null && cachedSiteJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(cachedSiteJson) as Map<String, dynamic>;
        _siteData = SiteData.fromJson(decoded);
      } catch (_) {}
    }
    _customerName = prefs.getString('ksr_cust_name') ?? '';
    _customerPhone = prefs.getString('ksr_cust_phone') ?? '';
    _customerAddress = prefs.getString('ksr_cust_address') ?? '';
    _coinsBalance = prefs.getInt('ksr_coins_balance') ?? 0;
    _referralCode = prefs.getString('ksr_referral_code') ?? '';
    _referredBy = prefs.getString('ksr_referred_by') ?? '';
    _hasRatedApp = prefs.getBool('ksr_has_rated_app') ?? false;
    _isLoggedIn = prefs.getBool('ksr_logged_in') ?? false;
    if (_isLoggedIn && _customerPhone.isNotEmpty) {
      unawaited(refreshRewards());
    }
    _isOtpVerified = prefs.getBool('ksr_otp_verified') ?? _isLoggedIn;
    _biometricEnabled = prefs.getBool('ksr_biometric_enabled') ?? true;
    final lastActiveMs = prefs.getInt('ksr_last_active_ms');
    _lastActiveAt = lastActiveMs != null
        ? DateTime.fromMillisecondsSinceEpoch(lastActiveMs)
        : null;
    if (_isLoggedIn && _lastActiveAt != null) {
      final inactive = DateTime.now().difference(_lastActiveAt!);
      if (inactive >= sessionInactivityLimit) {
        _isLoggedIn = false;
        _isOtpVerified = false;
        _sessionUnlocked = false;
        await prefs.setBool('ksr_logged_in', false);
        await prefs.setBool('ksr_otp_verified', false);
      }
    }
    if (_isLoggedIn) {
      // Refresh activity timestamp when session is still within 48h window.
      _lastActiveAt = DateTime.now();
      await prefs.setInt(
        'ksr_last_active_ms',
        _lastActiveAt!.millisecondsSinceEpoch,
      );
    }
    _selectedZoneKey = prefs.getString('ksr_zone_key') ?? 'local';
    final savedOrders = prefs.getString('ksr_orders');
    if (savedOrders != null && savedOrders.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedOrders) as List<dynamic>;
        _orders
          ..clear()
          ..addAll(decoded.map((e) => OrderRecord.fromJson(e as Map<String, dynamic>)));
      } catch (_) {}
    }
    notifyListeners();
  }

  Timer? _syncTimer;
  Timer? _retryTimer;

  void _startSyncTimer() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      unawaited(syncIfStale());
    });
  }

  Future<void> syncIfStale() async {
    final remoteVersion = await api.fetchSyncVersion();
    if (remoteVersion != null && remoteVersion != api.lastSyncVersion) {
      await refreshSiteData();
    } else if (!api.lastFetchSucceeded) {
      await refreshSiteData();
    }
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    _retryTimer?.cancel();
    super.dispose();
  }

  Future<void> refreshSiteData({bool force = false}) async {
    if (_isLoading && !force) return;
    _isLoading = true;
    notifyListeners();
    final live = await api.fetchLiveSiteData();
    if (live != null) {
      _retryTimer?.cancel();
      _siteData = live;
      if (_siteData.deliveryZones.isNotEmpty &&
          !_siteData.deliveryZones.any((z) => z.key == _selectedZoneKey)) {
        _selectedZoneKey = _siteData.deliveryZones.first.key;
      }
      if (api.lastRawSiteDataJson != null) {
        final prefs = await SharedPreferences.getInstance();
        unawaited(prefs.setString('ksr_cached_site_data', api.lastRawSiteDataJson!));
      }
      await _dispatchNewAdminNotifications();
    } else {
      // Cold-start fallback: schedule automatic retry in 2.5s so user doesn't need manual refresh.
      _retryTimer?.cancel();
      _retryTimer = Timer(const Duration(milliseconds: 2500), () {
        unawaited(refreshSiteData());
      });
    }
    _isLoading = false;
    notifyListeners();
  }

  bool _isNotifTypeEnabled(String type) {
    switch (type) {
      case 'promo':
      case 'price_drop':
        return _notifyOffers;
      case 'order':
        return _notifyOrders;
      case 'general':
      default:
        return _notifyHarvest;
    }
  }

  Future<void> _dispatchNewAdminNotifications() async {
    final incoming = appNotifications;
    if (incoming.isEmpty) return;

    final unseen = incoming.where((n) => !_seenNotifIds.contains(n.id)).toList();
    if (unseen.isEmpty) return;

    var pushedAny = false;
    for (final notif in unseen) {
      _seenNotifIds.add(notif.id);
      if (_isNotifTypeEnabled(notif.type)) {
        pushedAny = true;
        _pendingPopupNotification ??= notif;
        await NotificationService.showInstantNotification(
          id: notif.id.hashCode & 0x7fffffff,
          title: notif.title,
          body: notif.message,
          payload: notif.type,
        );
      }
    }

    if (pushedAny) {
      SoundService.success();
    }

    final prefs = await SharedPreferences.getInstance();
    final trimmed = _seenNotifIds.toList();
    if (trimmed.length > 50) {
      trimmed.removeRange(0, trimmed.length - 50);
    }
    await prefs.setStringList('ksr_seen_notif_ids', trimmed);
  }

  Future<void> markNotificationsRead() async {
    final ids = appNotifications.map((n) => n.id);
    _readNotifIds.addAll(ids);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final trimmed = _readNotifIds.toList();
    if (trimmed.length > 50) {
      trimmed.removeRange(0, trimmed.length - 50);
    }
    await prefs.setStringList('ksr_read_notif_ids', trimmed);
  }

  Future<void> deleteNotification(String id) async {
    _localNotifications.removeWhere((n) => n.id == id);
    _dismissedNotifIds.add(id);
    _readNotifIds.add(id);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final trimmed = _dismissedNotifIds.toList();
    if (trimmed.length > 80) {
      trimmed.removeRange(0, trimmed.length - 80);
    }
    await prefs.setStringList('ksr_dismissed_notif_ids', trimmed);
  }

  Future<void> clearAllNotifications() async {
    for (final n in appNotifications) {
      _dismissedNotifIds.add(n.id);
      _readNotifIds.add(n.id);
    }
    _localNotifications.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final trimmed = _dismissedNotifIds.toList();
    if (trimmed.length > 80) {
      trimmed.removeRange(0, trimmed.length - 80);
    }
    await prefs.setStringList('ksr_dismissed_notif_ids', trimmed);
  }

  final List<int> _tabHistory = <int>[];

  void setTab(int index) {
    if (index == _tabIndex) return;
    _tabHistory.add(_tabIndex);
    if (_tabHistory.length > 10) {
      _tabHistory.removeAt(0);
    }
    _tabIndex = index;
    notifyListeners();
  }

  /// Navigates back through tab history, or to Discover (tab 0).
  /// Returns true if a tab change occurred, false if already on Discover with empty history.
  bool goBackOrHome() {
    if (_tabHistory.isNotEmpty) {
      _tabIndex = _tabHistory.removeLast();
      notifyListeners();
      return true;
    }
    if (_tabIndex != 0) {
      _tabIndex = 0;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> setLanguage(String lang) async {
    if (lang != 'en' && lang != 'te' && lang != 'hi') return;
    _language = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ksr_lang', _language);
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    final next = switch (_language) {
      'en' => 'te',
      'te' => 'hi',
      _ => 'en',
    };
    await setLanguage(next);
  }

  Future<void> toggleTheme() async {
    _isDark = !_isDark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ksr_dark', _isDark);
    notifyListeners();
  }

  Future<void> toggleSoundEffects() async {
    _soundEffectsEnabled = !_soundEffectsEnabled;
    SoundService.enabled = _soundEffectsEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ksr_sfx_enabled', _soundEffectsEnabled);
    if (_soundEffectsEnabled) SoundService.tap();
    notifyListeners();
  }

  Future<void> toggleBuddyVoice() async {
    _buddyVoiceEnabled = !_buddyVoiceEnabled;
    SoundService.voiceEnabled = _buddyVoiceEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ksr_buddy_voice', _buddyVoiceEnabled);
    if (_buddyVoiceEnabled) SoundService.buddyVoiceCue();
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    SoundService.tap();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ksr_seen_onboarding', true);
  }

  Future<void> setAcceptedPolicies(bool value) async {
    _acceptedPolicies = value;
    SoundService.success();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ksr_policies_accepted', value);
  }

  Future<void> toggleFavorite(String slug) async {
    if (_favoriteSlugs.contains(slug)) {
      _favoriteSlugs.remove(slug);
    } else {
      _favoriteSlugs.add(slug);
    }
    SoundService.tap();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('ksr_favorites', _favoriteSlugs.toList());
  }

  Future<void> setApiBaseUrl(String url) async {
    final cleaned = url.trim().replaceAll(RegExp(r'/+$'), '');
    if (cleaned.isEmpty) return;
    api.baseUrl = cleaned;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ksr_api_url', cleaned);
    await refreshSiteData();
  }

  Future<void> selectZone(String key) async {
    final prevZone = currentZone;
    final oldMin = prevZone != null
        ? minQtyForDeliveryZone(prevZone.key, zone: prevZone)
        : 50;
    _selectedZoneKey = key;
    final nextZone = currentZone;
    final newMin = nextZone != null
        ? minQtyForDeliveryZone(nextZone.key, zone: nextZone)
        : 50;

    if (_cart.isNotEmpty &&
        (totalCartCount < newMin || (totalCartCount == oldMin && newMin != oldMin))) {
      final firstEntry = _cart.entries.first;
      final otherCount = totalCartCount - firstEntry.value.quantity;
      final targetQty = (newMin - otherCount).clamp(1, 1000000);
      _cart[firstEntry.key] = CartItem(
        product: firstEntry.value.product,
        quantity: targetQty,
      );
    }

    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ksr_zone_key', key);
  }

  Future<void> saveCustomerProfile({
    required String name,
    required String phone,
    String? address,
  }) async {
    _customerName = name.trim();
    _customerPhone = phone.trim();
    if (address != null) {
      _customerAddress = address.trim();
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ksr_cust_name', _customerName);
    await prefs.setString('ksr_cust_phone', _customerPhone);
    if (address != null) {
      await prefs.setString('ksr_cust_address', _customerAddress);
    }
  }

  Future<void> touchSessionActivity() async {
    if (!_isLoggedIn) return;
    _lastActiveAt = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      'ksr_last_active_ms',
      _lastActiveAt!.millisecondsSinceEpoch,
    );
  }

  /// Auto-logs out only when inactive for 48 hours or more.
  Future<bool> checkInactivityTimeout({DateTime? now}) async {
    if (!_isLoggedIn) return false;
    final checkTime = now ?? DateTime.now();
    if (_lastActiveAt != null &&
        checkTime.difference(_lastActiveAt!) >= sessionInactivityLimit) {
      await logout();
      return true;
    }
    await touchSessionActivity();
    return false;
  }

  Future<void> loginWithPhone({
    required String name,
    required String phone,
  }) async {
    _customerName = name.trim();
    _customerPhone = phone.trim();
    _isLoggedIn = true;
    _isOtpVerified = true;
    _sessionUnlocked = true;
    _lastActiveAt = DateTime.now();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ksr_cust_name', _customerName);
    await prefs.setString('ksr_cust_phone', _customerPhone);
    await prefs.setBool('ksr_logged_in', true);
    await prefs.setBool('ksr_otp_verified', true);
    await prefs.setInt(
      'ksr_last_active_ms',
      _lastActiveAt!.millisecondsSinceEpoch,
    );
    unawaited(
      api.recordCustomerLogin(
        name: _customerName,
        phone: _customerPhone,
        authMethod: 'sim_otp',
        otpVerified: true,
      ),
    );
    _sendLoginWelcomeAlert();
  }

  Future<void> loginEmergency({
    required String name,
    required String phone,
  }) async {
    _customerName = name.trim();
    _customerPhone = phone.trim();
    _isLoggedIn = true;
    _isOtpVerified = false;
    _sessionUnlocked = true;
    _lastActiveAt = DateTime.now();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ksr_cust_name', _customerName);
    await prefs.setString('ksr_cust_phone', _customerPhone);
    await prefs.setBool('ksr_logged_in', true);
    await prefs.setBool('ksr_otp_verified', false);
    await prefs.setInt(
      'ksr_last_active_ms',
      _lastActiveAt!.millisecondsSinceEpoch,
    );
    unawaited(
      api.recordCustomerLogin(
        name: _customerName,
        phone: _customerPhone,
        authMethod: 'emergency',
        otpVerified: false,
      ),
    );
    _sendLoginWelcomeAlert();
  }

  Future<void> markOtpVerified() async {
    _isOtpVerified = true;
    _lastActiveAt = DateTime.now();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ksr_otp_verified', true);
    await prefs.setInt(
      'ksr_last_active_ms',
      _lastActiveAt!.millisecondsSinceEpoch,
    );
    if (_customerPhone.isNotEmpty) {
      unawaited(
        api.recordCustomerLogin(
          name: _customerName,
          phone: _customerPhone,
          authMethod: 'otp_guard',
          otpVerified: true,
        ),
      );
    }
  }

  Future<void> unlockSession() async {
    _sessionUnlocked = true;
    _lastActiveAt = DateTime.now();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      'ksr_last_active_ms',
      _lastActiveAt!.millisecondsSinceEpoch,
    );
    if (_customerPhone.isNotEmpty) {
      unawaited(
        api.recordCustomerLogin(
          name: _customerName,
          phone: _customerPhone,
          authMethod: 'biometric',
          otpVerified: _isOtpVerified,
        ),
      );
    }
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    _biometricEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ksr_biometric_enabled', enabled);
  }

  Future<void> setHasRatedApp() async {
    _hasRatedApp = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ksr_has_rated_app', true);
  }

  void setUseCoinsAtCheckout(bool value) {
    _useCoinsAtCheckout = value && _coinsBalance > 0;
    notifyListeners();
  }

  Future<void> refreshRewards() async {
    if (_customerPhone.trim().isEmpty) return;
    final res = await api.fetchRewards(_customerPhone);
    if (res != null) {
      _coinsBalance = res.coinsBalance;
      _referralCode = res.referralCode;
      _referredBy = res.referredBy;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('ksr_coins_balance', _coinsBalance);
      await prefs.setString('ksr_referral_code', _referralCode);
      await prefs.setString('ksr_referred_by', _referredBy);
      notifyListeners();
    }
  }

  Future<int> earnCoinsForOrder(double orderAmount) async {
    if (_customerPhone.trim().isEmpty) return 0;
    final res = await api.earnCoins(phone: _customerPhone, orderAmount: orderAmount);
    if (res != null) {
      _coinsBalance = res.coinsBalance;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('ksr_coins_balance', _coinsBalance);
      notifyListeners();
      return res.earned;
    }
    return 0;
  }

  Future<void> redeemUsedCoins(int usedCoins) async {
    if (usedCoins <= 0 || _customerPhone.trim().isEmpty) return;
    final updated = await api.redeemCoins(phone: _customerPhone, coins: usedCoins);
    if (updated != null) {
      _coinsBalance = updated;
      _useCoinsAtCheckout = false;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('ksr_coins_balance', _coinsBalance);
      notifyListeners();
    }
  }

  Future<({bool ok, String? error, int bonus})> claimReferralCode(String code) async {
    if (_customerPhone.trim().isEmpty) {
      return (ok: false, error: 'Please sign in first.', bonus: 0);
    }
    final res = await api.applyReferralCode(
      phone: _customerPhone,
      referralCode: code,
    );
    if (res.ok) {
      _coinsBalance = res.coinsBalance;
      _referredBy = code.trim().toUpperCase();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('ksr_coins_balance', _coinsBalance);
      await prefs.setString('ksr_referred_by', _referredBy);
      notifyListeners();
    }
    return (ok: res.ok, error: res.error, bonus: res.bonus);
  }

  Future<void> logout() async {
    final prevName = _customerName;
    final prevPhone = _customerPhone;
    _isLoggedIn = false;
    _isOtpVerified = false;
    _sessionUnlocked = false;
    _lastActiveAt = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ksr_logged_in', false);
    await prefs.setBool('ksr_otp_verified', false);
    await prefs.remove('ksr_last_active_ms');
    if (prevPhone.isNotEmpty) {
      unawaited(
        api.recordCustomerLogin(
          name: prevName,
          phone: prevPhone,
          authMethod: 'logout',
          otpVerified: false,
        ),
      );
    }
  }

  /// Clears all local user PII, orders, favorites, and session after backend deletion.
  Future<void> completeAccountDeletion() async {
    _customerName = '';
    _customerPhone = '';
    _customerAddress = '';
    _isLoggedIn = false;
    _isOtpVerified = false;
    _sessionUnlocked = false;
    _lastActiveAt = null;
    _orders.clear();
    _favoriteSlugs.clear();
    _cart.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('ksr_cust_name');
    await prefs.remove('ksr_cust_phone');
    await prefs.remove('ksr_cust_address');
    await prefs.remove('ksr_orders');
    await prefs.remove('ksr_favorites');
    await prefs.remove('ksr_last_active_ms');
    await prefs.setBool('ksr_logged_in', false);
    await prefs.setBool('ksr_otp_verified', false);
  }

  DeliveryZone? get currentZone {
    if (_siteData.deliveryZones.isEmpty) return null;
    return _siteData.deliveryZones.firstWhere(
      (z) => z.key == _selectedZoneKey,
      orElse: () => _siteData.deliveryZones.first,
    );
  }

  int get totalCartCount =>
      _cart.values.fold(0, (sum, item) => sum + item.quantity);

  double get cartSubtotal =>
      _cart.values.fold(0.0, (sum, item) => sum + item.lineTotal);

  bool isPerPieceDeliveryZone(String key) => true;

  int perPieceChargeForDeliveryZone(String key, {DeliveryZone? zone}) {
    if (zone?.perPieceCharge != null) return zone!.perPieceCharge!;
    return key == 'yanam' ? 3 : 2;
  }

  int minQtyForDeliveryZone(String key, {DeliveryZone? zone}) {
    if (zone?.minOrderQty != null) return zone!.minOrderQty!;
    if (key == 'rajahmundry' ||
        key == 'kakinada' ||
        key == 'amalapuram' ||
        key == 'yanam') {
      return 800;
    }
    return 50;
  }

  String orderRequirementForDeliveryZone(String key, {DeliveryZone? zone}) {
    if (zone?.orderRequirement != null && zone!.orderRequirement!.trim().isNotEmpty) {
      return zone.orderRequirement!.trim();
    }
    if (key == 'local') return 'Same-day delivery';
    if (key == 'samalkot' || key == 'westGodavari') {
      return 'Confirm delivery schedule';
    }
    return 'Order 1 day in advance';
  }

  int get deliveryFee {
    if (_cart.isEmpty) return 0;
    final zone = currentZone;
    if (zone == null) return 0;
    return totalCartCount * perPieceChargeForDeliveryZone(zone.key, zone: zone);
  }

  static const List<CouponItem> _fallbackCoupons = [
    CouponItem(
      id: 'default_godavari10',
      code: 'GODAVARI10',
      title: '10% Off Harvest Orders',
      discountType: 'percent',
      discountValue: 10,
    ),
    CouponItem(
      id: 'default_wedding5',
      code: 'WEDDING5',
      title: '5% Off Wedding & Bulk Orders',
      discountType: 'percent',
      discountValue: 5,
    ),
    CouponItem(
      id: 'default_harvest50',
      code: 'HARVEST50',
      title: '₹50 Flat Off (Min ₹300)',
      discountType: 'flat',
      discountValue: 50,
      minOrderValue: 300,
    ),
  ];

  List<CouponItem> get activeCoupons {
    final live = _siteData.coupons.where((c) => c.isActive).toList();
    if (live.isNotEmpty) return live;
    return _fallbackCoupons;
  }

  double get couponDiscount =>
      calculateCouponDiscount(_appliedCoupon, cartSubtotal, coupons: activeCoupons);

  double get grandTotal =>
      (cartSubtotal - couponDiscount + deliveryFee).clamp(0, double.infinity);

  static double calculateCouponDiscount(
    String code,
    double subtotal, {
    List<CouponItem>? coupons,
  }) {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return 0.0;
    final pool = coupons ?? _fallbackCoupons;
    final match = pool.where((c) => c.code == normalized && c.isActive).toList();
    if (match.isNotEmpty) {
      final c = match.first;
      if (subtotal < c.minOrderValue) return 0.0;
      double discount = c.discountType == 'flat'
          ? c.discountValue
          : subtotal * (c.discountValue / 100.0);
      if (c.maxDiscount > 0 && discount > c.maxDiscount) {
        discount = c.maxDiscount;
      }
      return discount.clamp(0.0, subtotal);
    }
    return 0.0;
  }

  String? applyCoupon(String code) {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      _appliedCoupon = '';
      notifyListeners();
      return null;
    }
    final match = activeCoupons.where((c) => c.code == normalized).toList();
    if (match.isEmpty) {
      final examples = activeCoupons.take(3).map((c) => c.code).join(', ');
      return 'Invalid or inactive coupon.${examples.isNotEmpty ? ' Try $examples.' : ''}';
    }
    final c = match.first;
    if (c.expiresAt.trim().isNotEmpty) {
      final exp = DateTime.tryParse(c.expiresAt.trim());
      if (exp != null && DateTime.now().isAfter(exp.add(const Duration(days: 1)))) {
        return 'Coupon ${c.code} has expired.';
      }
    }
    if (c.usageLimit > 0 && c.usedCount >= c.usageLimit) {
      return 'Coupon ${c.code} usage limit reached.';
    }
    if (cartSubtotal < c.minOrderValue) {
      return '${c.code} requires a minimum order of ₹${c.minOrderValue.toStringAsFixed(0)}.';
    }
    _appliedCoupon = normalized;
    SoundService.success();
    notifyListeners();
    return null;
  }

  void removeCoupon() {
    _appliedCoupon = '';
    notifyListeners();
  }

  Future<void> setNotificationPref(String key, bool val) async {
    if (key == 'harvest') _notifyHarvest = val;
    if (key == 'offers') _notifyOffers = val;
    if (key == 'orders') _notifyOrders = val;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ksr_notif_$key', val);
  }

  int quantityOf(String slug) => _cart[slug]?.quantity ?? 0;

  void addToCart(ProductItem product, {int qty = 1}) {
    if (product.isCustomPricing) return;
    SoundService.tap();
    if (_cart.containsKey(product.slug)) {
      _cart[product.slug]!.quantity += qty;
    } else {
      _cart[product.slug] = CartItem(product: product, quantity: qty);
    }
    notifyListeners();
  }

  void updateQty(String slug, int newQty) {
    if (!_cart.containsKey(slug)) return;
    if (newQty <= 0) {
      _cart.remove(slug);
    } else {
      _cart[slug]!.quantity = newQty;
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    _appliedCoupon = '';
    notifyListeners();
  }

  Future<void> addOrder(OrderRecord order) async {
    _orders.insert(0, order);
    if (_orders.length > 50) {
      _orders.removeRange(50, _orders.length);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'ksr_orders',
      jsonEncode(_orders.map((o) => o.toJson()).toList()),
    );
    unawaited(api.submitOrder(order));
    _triggerUserAutoAlert(
      idPrefix: 'order_placed',
      title: 'Order #${order.orderRef} Placed! ✅',
      body:
          'Thank you${_customerName.isNotEmpty ? ', $_customerName' : ''}! Your order of ₹${order.totalAmount.toStringAsFixed(0)} has been received by KSR Coconuts™.',
      type: 'order',
    );
  }

  Future<void> deleteOrder(String orderRef) async {
    _orders.removeWhere((o) => o.orderRef == orderRef);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'ksr_orders',
      jsonEncode(_orders.map((o) => o.toJson()).toList()),
    );
  }

  void reorderFrom(OrderRecord order) {
    for (final entry in order.items) {
      final match = _siteData.products.where((p) => p.slug == entry.slug);
      if (match.isNotEmpty) {
        addToCart(match.first, qty: entry.quantity);
      }
    }
    setTab(2);
  }

  String t(String en, String te, [String? hi]) {
    if (isTelugu) return te;
    if (isHindi) return hi ?? kHindiStrings[en] ?? en;
    return en;
  }
}
