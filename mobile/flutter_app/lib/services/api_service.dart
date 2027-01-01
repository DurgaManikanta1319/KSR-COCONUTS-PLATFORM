import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../data/seed_data.dart';
import '../models/site_models.dart';

class ApiService {
  // Default points to Android emulator localhost -> Next.js dev server.
  // Users can change this in Farm -> App Settings to their deployed domain (e.g., https://www.ksrcoconuts.online).
  String baseUrl;
  String? _adminCookie;
  int? lastSyncVersion;
  String? lastRawSiteDataJson;
  bool lastFetchSucceeded = false;

  bool get isAdminLoggedIn => _adminCookie != null && _adminCookie!.isNotEmpty;

  ApiService({String? baseUrl})
      : baseUrl = baseUrl ?? 'https://www.ksrcoconuts.online';

  Future<int?> fetchSyncVersion() async {
    try {
      final uri = Uri.parse('$baseUrl/api/public/version');
      final res = await http.get(uri).timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        final v = decoded['version'];
        if (v is int) return v;
      }
    } catch (_) {
      // Ignore transient network errors
    }
    return null;
  }

  /// Fetches live site data with cold-start retry & backoff.
  /// Returns null if the backend could not be reached after retries.
  Future<SiteData?> fetchLiveSiteData() async {
    const timeouts = [
      Duration(seconds: 10),
      Duration(seconds: 15),
      Duration(seconds: 15),
    ];
    final uri = Uri.parse('$baseUrl/api/public/site-data');

    for (var attempt = 0; attempt < timeouts.length; attempt++) {
      try {
        final res = await http.get(uri).timeout(timeouts[attempt]);
        if (res.statusCode == 200) {
          final decoded = jsonDecode(res.body) as Map<String, dynamic>;
          final v = decoded['version'];
          if (v is int) lastSyncVersion = v;
          lastRawSiteDataJson = res.body;
          lastFetchSucceeded = true;
          return SiteData.fromJson(decoded);
        }
        if (res.statusCode != 502 && res.statusCode != 503 && res.statusCode != 504) {
          break;
        }
      } catch (_) {
        // Backend may be waking up from cold start; retry after short delay.
      }
      if (attempt < timeouts.length - 1) {
        await Future<void>.delayed(const Duration(milliseconds: 600));
      }
    }
    lastFetchSucceeded = false;
    return null;
    
  }

  Future<SiteData> fetchSiteData() async {
    return (await fetchLiveSiteData()) ?? SeedData.defaultSiteData();
  }

  Future<bool> submitInquiry({
    required String section,
    required String customerName,
    required String phone,
    String productName = '',
    String email = '',
    String quantity = '',
    String message = '',
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/public/inquiries');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'section': section,
              'productName': productName,
              'customerName': customerName,
              'phone': phone,
              'email': email,
              'quantity': quantity,
              'message': message,
            }),
          )
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  Future<bool> submitPayment({
    required String orderRef,
    required String productSlug,
    required String productName,
    required double unitPrice,
    required int quantity,
    required double totalAmount,
    required String upiId,
    required String customerName,
    required String customerPhone,
    required String utrNumber,
    String notes = '',
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/public/payments');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'orderRef': orderRef,
              'productSlug': productSlug,
              'productName': productName,
              'unitPrice': unitPrice,
              'quantity': quantity,
              'totalAmount': totalAmount,
              'upiId': upiId,
              'customerName': customerName,
              'customerPhone': customerPhone,
              'utrNumber': utrNumber,
              'notes': notes,
            }),
          )
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> createCashfreeOrder({
    required String orderRef,
    required String productSlug,
    required String productName,
    required double unitPrice,
    required int quantity,
    required double totalAmount,
    required String customerName,
    required String customerPhone,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/public/cashfree/create-order');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'orderRef': orderRef,
              'productSlug': productSlug,
              'productName': productName,
              'unitPrice': unitPrice,
              'quantity': quantity,
              'totalAmount': totalAmount,
              'customerName': customerName,
              'customerPhone': customerPhone,
            }),
          )
          .timeout(const Duration(seconds: 8));
      final trimmed = res.body.trimLeft();
      if (!trimmed.startsWith('{') && !trimmed.startsWith('[')) {
        return {
          'configured': false,
          'error': res.statusCode == 404
              ? 'Cashfree is not deployed on the live server yet — please use UPI QR or WhatsApp below.'
              : 'Cashfree gateway temporarily unavailable — please use UPI QR or WhatsApp below.',
        };
      }
      final data = jsonDecode(res.body);
      if (data is Map<String, dynamic>) return data;
      return {'configured': false, 'error': 'Unexpected Cashfree response'};
    } catch (_) {
      return {
        'configured': false,
        'error': 'Cashfree slow/unreachable — please use UPI QR or WhatsApp below.',
      };
    }
  }

  Future<Map<String, dynamic>> verifyCashfreeOrder(String orderId) async {
    try {
      final uri = Uri.parse('$baseUrl/api/public/cashfree/verify');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'orderId': orderId}),
          )
          .timeout(const Duration(seconds: 8));
      if (!res.body.trimLeft().startsWith('{')) return {'paid': false};
      final data = jsonDecode(res.body);
      if (data is Map<String, dynamic>) return data;
      return {'paid': false};
    } catch (_) {
      return {'paid': false};
    }
  }

  Future<bool> recordCustomerLogin({
    required String name,
    required String phone,
    required String authMethod,
    required bool otpVerified,
    bool success = true,
    String reason = '',
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/public/customer-login');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              'phone': phone,
              'authMethod': authMethod,
              'otpVerified': otpVerified,
              'success': success,
              'device': defaultTargetPlatform.name,
              'reason': reason,
            }),
          )
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  Future<bool> submitOrder(OrderRecord order) async {
    try {
      final uri = Uri.parse('$baseUrl/api/public/orders');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'orderRef': order.orderRef,
              'customerName': order.customerName,
              'customerPhone': order.customerPhone,
              'deliveryAddress': order.zoneName,
              'paymentMethod': order.paymentMethod,
              'totalAmount': order.totalAmount,
              'items': order.items
                  .map(
                    (i) => {
                      'slug': i.slug,
                      'title': i.title,
                      'quantity': i.quantity,
                      'unitPrice': i.unitPrice,
                    },
                  )
                  .toList(),
            }),
          )
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  Future<bool> registerFcmToken({
    required String token,
    String phone = '',
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/public/fcm-token');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'token': token,
              'phone': phone,
              'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
            }),
          )
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  static String buildUpiUri({
    required String upiId,
    required String payeeName,
    required double amount,
    required String note,
  }) {
    final params = {
      'pa': upiId,
      'pn': payeeName,
      'am': amount.toStringAsFixed(0),
      'cu': 'INR',
      'tn': note,
    };
    return Uri(scheme: 'upi', host: 'pay', queryParameters: params).toString();
  }

  static Future<bool> openWhatsApp(String phone, String message) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final uri = Uri.parse(
      'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}',
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> openUpiApp(String upiUri) async {
    final uri = Uri.parse(upiUri);
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> callPhone(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    return launchUrl(uri);
  }

  static Future<bool> openExternalUrl(String url) async {
    final uri = Uri.parse(url);
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<String?> adminLogin(String email, String password) async {
    try {
      final uri = Uri.parse('$baseUrl/api/admin/auth/login');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email.trim(), 'password': password}),
          )
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final rawCookie = res.headers['set-cookie'];
        if (rawCookie != null && rawCookie.isNotEmpty) {
          _adminCookie = rawCookie.split(';').first;
        } else {
          _adminCookie = 'session=ok';
        }
        return null;
      }
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      return (body['error'] ?? 'Login failed (${res.statusCode})').toString();
    } catch (e) {
      return 'Cannot reach $baseUrl ($e)';
    }
  }

  void adminLogout() {
    _adminCookie = null;
  }

  Map<String, String> get _authHeaders => {
        'Content-Type': 'application/json',
        'Cookie': ?_adminCookie,
      };

  Future<List<Map<String, dynamic>>> fetchAdminList(String endpoint) async {
    try {
      final uri = Uri.parse('$baseUrl/api/admin/$endpoint');
      final res = await http
          .get(uri, headers: _authHeaders)
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is List) {
          return decoded.cast<Map<String, dynamic>>();
        }
        if (decoded is Map<String, dynamic> && decoded['items'] is List) {
          return (decoded['items'] as List).cast<Map<String, dynamic>>();
        }
      }
    } catch (_) {}
    return [];
  }

  Future<bool> toggleAdminProductStock(String id, bool stock) async {
    try {
      final uri = Uri.parse('$baseUrl/api/admin/products/$id');
      final res = await http
          .patch(
            uri,
            headers: _authHeaders,
            body: jsonEncode({'stock': stock}),
          )
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Submits validated user feedback/suggestions to MongoDB via `/api/public/feedback`.
  Future<({bool ok, String? error, String? id})> submitFeedback({
    required String category,
    required String subject,
    required String message,
    String? screenshotDataUrl,
    required String customerName,
    required String phone,
    String appVersion = '1.0.7',
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/public/feedback');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'category': category,
              'subject': subject,
              'message': message,
              'screenshotDataUrl': screenshotDataUrl ?? '',
              'customerName': customerName,
              'phone': phone,
              'appVersion': appVersion,
            }),
          )
          .timeout(const Duration(seconds: 15));
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 201 && body['ok'] == true) {
        return (ok: true, error: null, id: body['id']?.toString());
      }
      return (
        ok: false,
        error: (body['error'] ?? 'Could not submit feedback (${res.statusCode})')
            .toString(),
        id: null,
      );
    } catch (e) {
      return (
        ok: false,
        error: 'Network error while submitting feedback: $e',
        id: null,
      );
    }
  }

  /// Executes permanent account deletion / PII anonymization via `/api/public/delete-account`.
  Future<({bool ok, String? error, String? retentionNote})> deleteAccount({
    required String phone,
    required String confirmationText,
    required bool verified,
    String? reason,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/public/delete-account');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'phone': phone,
              'confirmationText': confirmationText,
              'verified': verified,
              'reason': reason ?? '',
            }),
          )
          .timeout(const Duration(seconds: 15));
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 200 && body['ok'] == true) {
        return (
          ok: true,
          error: null,
          retentionNote: body['retentionNote']?.toString(),
        );
      }
      return (
        ok: false,
        error: (body['error'] ?? 'Account deletion failed (${res.statusCode})')
            .toString(),
        retentionNote: null,
      );
    } catch (e) {
      return (
        ok: false,
        error: 'Network error during account deletion: $e',
        retentionNote: null,
      );
    }
  }

  Future<({int coinsBalance, String referralCode, String referredBy})?> fetchRewards(
    String phone,
  ) async {
    if (phone.trim().isEmpty) return null;
    try {
      final uri = Uri.parse(
        '$baseUrl/api/public/rewards?phone=${Uri.encodeComponent(phone.trim())}',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final b = jsonDecode(res.body) as Map<String, dynamic>;
        return (
          coinsBalance: (b['coinsBalance'] as num?)?.toInt() ?? 0,
          referralCode: (b['referralCode'] ?? '').toString(),
          referredBy: (b['referredBy'] ?? '').toString(),
        );
      }
    } catch (_) {}
    return null;
  }

  Future<({int earned, int coinsBalance})?> earnCoins({
    required String phone,
    required double orderAmount,
  }) async {
    if (phone.trim().isEmpty) return null;
    try {
      final uri = Uri.parse('$baseUrl/api/public/rewards');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'action': 'earn',
              'phone': phone.trim(),
              'orderAmount': orderAmount,
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final b = jsonDecode(res.body) as Map<String, dynamic>;
        return (
          earned: (b['earned'] as num?)?.toInt() ?? 0,
          coinsBalance: (b['coinsBalance'] as num?)?.toInt() ?? 0,
        );
      }
    } catch (_) {}
    return null;
  }

  Future<int?> redeemCoins({
    required String phone,
    required int coins,
  }) async {
    if (phone.trim().isEmpty || coins <= 0) return null;
    try {
      final uri = Uri.parse('$baseUrl/api/public/rewards');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'action': 'redeem',
              'phone': phone.trim(),
              'coins': coins,
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final b = jsonDecode(res.body) as Map<String, dynamic>;
        return (b['coinsBalance'] as num?)?.toInt();
      }
    } catch (_) {}
    return null;
  }

  Future<({bool ok, String? error, int bonus, int coinsBalance})> applyReferralCode({
    required String phone,
    required String referralCode,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/public/rewards');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'action': 'apply_referral',
              'phone': phone.trim(),
              'referralCode': referralCode.trim().toUpperCase(),
            }),
          )
          .timeout(const Duration(seconds: 10));
      final b = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 200 && b['ok'] == true) {
        return (
          ok: true,
          error: null,
          bonus: (b['bonus'] as num?)?.toInt() ?? 25,
          coinsBalance: (b['coinsBalance'] as num?)?.toInt() ?? 0,
        );
      }
      return (
        ok: false,
        error: (b['error'] ?? 'Could not apply referral code').toString(),
        bonus: 0,
        coinsBalance: 0,
      );
    } catch (e) {
      return (
        ok: false,
        error: 'Network error: $e',
        bonus: 0,
        coinsBalance: 0,
      );
    }
  }
}
