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

  bool get isAdminLoggedIn => _adminCookie != null && _adminCookie!.isNotEmpty;

  ApiService({String? baseUrl})
      : baseUrl = baseUrl ??
            (kReleaseMode
                ? 'https://www.ksrcoconuts.online'
                : 'http://localhost:3000');

  Future<int?> fetchSyncVersion() async {
    try {
      final uri = Uri.parse('$baseUrl/api/public/version');
      final res = await http.get(uri).timeout(const Duration(seconds: 3));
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

  Future<SiteData> fetchSiteData() async {
    try {
      final uri = Uri.parse('$baseUrl/api/public/site-data');
      final res = await http.get(uri).timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        final v = decoded['version'];
        if (v is int) lastSyncVersion = v;
        return SiteData.fromJson(decoded);
      }
    } catch (_) {
      // Graceful offline/local fallback
    }
    return SeedData.defaultSiteData();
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
}
