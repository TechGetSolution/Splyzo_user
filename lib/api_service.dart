import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'demo_data.dart';
import 'models.dart';
import 'tracking.dart';

/// Backend ne request reject ki (non-2xx). Network fail se alag hai:
/// reject par aage nahi badhna, network fail par demo fallback chalta hai.
class ApiException implements Exception {
  final int statusCode;
  final String message;
  const ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// OTP bhejne ka natija: backend se gaya, demo fallback (backend band),
/// ya backend ne reject kiya.
enum OtpRequestStatus { sent, demoFallback, rejected }

class OtpRequestResult {
  final OtpRequestStatus status;
  final String? message;
  const OtpRequestResult(this.status, {this.message});

  bool get canContinue => status != OtpRequestStatus.rejected;
  bool get isDemo => status == OtpRequestStatus.demoFallback;
}

/// OTP verify ka natija: backend ne sahi mana, demo mein accept hua
/// (backend band), galat OTP (backend ka 400/401/403), ya backend ne
/// kisi aur wajah se reject kiya.
enum OtpVerifyStatus { verified, demoAccepted, invalidOtp, rejected }

class OtpVerifyResult {
  final OtpVerifyStatus status;
  final String? message;
  const OtpVerifyResult(this.status, {this.message});

  bool get isSuccess =>
      status == OtpVerifyStatus.verified ||
      status == OtpVerifyStatus.demoAccepted;
  bool get isDemo => status == OtpVerifyStatus.demoAccepted;
  bool get isInvalidOtp => status == OtpVerifyStatus.invalidOtp;
}

/// Google login ke baad backend se mila user (naam/email/phone).
class GoogleLoginResult {
  final String? name;
  final String? email;
  final String? phone;
  const GoogleLoginResult({this.name, this.email, this.phone});
}

/// Splyzo API service. Contract: docs/MASTER_PLAN.md (base /api/v1).
/// Base URL --dart-define=API_BASE_URL se aata hai.
/// Har method fail hone par exception throw karta hai; caller demo data
/// fallback use karta hai, taaki backend band ho to bhi app chale.
/// Auth (OTP/Google) methods isse alag hain: unka result demo vs
/// galat/reject saaf batata hai, taaki galat OTP par aage na badhein.
class ApiService {
  final String baseUrl;
  final http.Client _client;
  String? token;

  ApiService({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ??
            const String.fromEnvironment(
              'API_BASE_URL',
              defaultValue: 'http://10.0.2.2:4000/api/v1',
            ),
        _client = client ?? http.Client();

  Map<String, String> get _headers => <String, String>{
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Uri _uri(String path, [Map<String, String>? query]) {
    final String clean = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$clean$path').replace(queryParameters: query);
  }

  /// Backend ke error body se insaani message nikalo (ho to).
  String? _errorMessage(http.Response res) {
    try {
      final dynamic body = jsonDecode(res.body);
      if (body is Map) {
        final dynamic msg = body['message'] ?? body['error'];
        if (msg != null && msg.toString().trim().isNotEmpty) {
          return msg.toString().trim();
        }
      }
    } catch (_) {
      // Body JSON nahi hai: koi message nahi.
    }
    return null;
  }

  dynamic _decode(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
          res.statusCode, _errorMessage(res) ?? 'API error ${res.statusCode}');
    }
    final dynamic body = jsonDecode(res.body);
    if (body is Map && body.containsKey('data')) return body['data'];
    return body;
  }

  /// Network fail (backend band / timeout) hai ya nahi — sirf isi par
  /// demo fallback chalta hai, backend ke reject par nahi.
  bool _isNetworkFailure(Object e) =>
      e is http.ClientException ||
      e is TimeoutException ||
      e is SocketException;

  List<Map<String, dynamic>> _asList(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map>()
          .map((Map e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  /// OTP bhejo. Backend band ho (network fail) to demoFallback —
  /// OTP screen khulegi aur demo OTP chalega. Backend reject kare
  /// to rejected, caller aage nahi badhega.
  Future<OtpRequestResult> requestOtp(String phone) async {
    try {
      final http.Response res = await _client
          .post(
            _uri('/auth/request-otp'),
            headers: _headers,
            body: jsonEncode(<String, dynamic>{
              'phone': phone,
              'role': 'customer',
            }),
          )
          .timeout(const Duration(seconds: 5));
      if (res.statusCode < 200 || res.statusCode >= 300) {
        return OtpRequestResult(OtpRequestStatus.rejected,
            message: _errorMessage(res));
      }
      return const OtpRequestResult(OtpRequestStatus.sent);
    } catch (e) {
      if (_isNetworkFailure(e)) {
        return const OtpRequestResult(OtpRequestStatus.demoFallback);
      }
      rethrow;
    }
  }

  /// OTP verify karo. Backend sahi mane to verified (token save),
  /// backend band ho to demoAccepted (purana demo behaviour), backend
  /// 400/401/403 de to invalidOtp (aage bilkul nahi badhna), aur koi
  /// aur reject aaye to rejected.
  Future<OtpVerifyResult> verifyOtp(String phone, String otp,
      {String? name}) async {
    try {
      final http.Response res = await _client
          .post(
            _uri('/auth/verify-otp'),
            headers: _headers,
            body: jsonEncode(<String, dynamic>{
              'phone': phone,
              'otp': otp,
              'role': 'customer',
              if (name != null && name.isNotEmpty) 'name': name,
            }),
          )
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 400 ||
          res.statusCode == 401 ||
          res.statusCode == 403) {
        return OtpVerifyResult(OtpVerifyStatus.invalidOtp,
            message: _errorMessage(res));
      }
      if (res.statusCode < 200 || res.statusCode >= 300) {
        return OtpVerifyResult(OtpVerifyStatus.rejected,
            message: _errorMessage(res));
      }
      final dynamic data = _decode(res);
      if (data is Map && data['token'] != null) {
        token = data['token'].toString();
      }
      return const OtpVerifyResult(OtpVerifyStatus.verified);
    } catch (e) {
      if (_isNetworkFailure(e)) {
        return const OtpVerifyResult(OtpVerifyStatus.demoAccepted);
      }
      rethrow;
    }
  }

  /// Google idToken backend ko bhejo: POST /auth/google {idToken}
  /// -> {token, user}. Token save hota hai, user ka naam/email/phone
  /// wapas milta hai. Backend reject kare to ApiException, network
  /// fail par ClientException/Timeout — dono par caller OTP login
  /// ka raasta dikhata hai (Google ka demo fallback nahi hai).
  Future<GoogleLoginResult> googleLogin(String idToken) async {
    final http.Response res = await _client
        .post(
          _uri('/auth/google'),
          headers: _headers,
          body: jsonEncode(<String, dynamic>{'idToken': idToken}),
        )
        .timeout(const Duration(seconds: 8));
    final dynamic data = _decode(res);
    if (data is Map) {
      if (data['token'] != null) token = data['token'].toString();
      final dynamic rawUser = data['user'];
      final Map<dynamic, dynamic> user = rawUser is Map ? rawUser : data;
      String? pick(List<String> keys) {
        for (final String k in keys) {
          final dynamic v = user[k];
          if (v != null && v.toString().trim().isNotEmpty) {
            return v.toString().trim();
          }
        }
        return null;
      }

      return GoogleLoginResult(
        name: pick(<String>['name', 'displayName']),
        email: pick(<String>['email']),
        phone: pick(<String>['phone', 'phoneNumber']),
      );
    }
    return const GoogleLoginResult();
  }

  Future<List<Category>> fetchCategories() async {
    final http.Response res = await _client
        .get(_uri('/categories'), headers: _headers)
        .timeout(const Duration(seconds: 5));
    return _asList(_decode(res)).map(Category.fromJson).toList();
  }

  Future<List<Supplier>> fetchSuppliers({
    String? search,
    bool? openNow,
    bool? topRated,
  }) async {
    final Map<String, String> q = <String, String>{
      if (search != null && search.isNotEmpty) 'search': search,
      if (openNow == true) 'openNow': 'true',
      if (topRated == true) 'topRated': 'true',
    };
    final http.Response res = await _client
        .get(_uri('/suppliers', q.isEmpty ? null : q), headers: _headers)
        .timeout(const Duration(seconds: 5));
    return _asList(_decode(res)).map(Supplier.fromJson).toList();
  }

  /// User ki current location ke paas wale suppliers, distance ke order mein.
  Future<List<Supplier>> fetchNearbySuppliers(double lat, double lng,
      {double radiusKm = 15}) async {
    final http.Response res = await _client
        .get(
            _uri('/suppliers/nearby', <String, String>{
              'lat': lat.toString(),
              'lng': lng.toString(),
              'radiusKm': radiusKm.toString(),
            }),
            headers: _headers)
        .timeout(const Duration(seconds: 5));
    return _asList(_decode(res)).map(Supplier.fromJson).toList();
  }

  Future<List<Product>> fetchProducts({
    String? search,
    String? categoryId,
    String? supplierId,
    bool? inStock,
  }) async {
    final Map<String, String> q = <String, String>{
      if (search != null && search.isNotEmpty) 'search': search,
      if (categoryId != null && categoryId.isNotEmpty) 'categoryId': categoryId,
      if (supplierId != null && supplierId.isNotEmpty) 'supplierId': supplierId,
      if (inStock == true) 'inStock': 'true',
    };
    final http.Response res = await _client
        .get(_uri('/products', q.isEmpty ? null : q), headers: _headers)
        .timeout(const Duration(seconds: 5));
    return _asList(_decode(res)).map(Product.fromJson).toList();
  }

  Future<OrderModel> createOrder({
    required List<CartItem> items,
    required String address,
    required String contactName,
    required String contactPhone,
    required String paymentMethod,
    String deliveryOption = 'STANDARD',
    String? couponCode,
    double discount = 0,
    double deliveryCharge = 0,
    String? scheduledAt,
  }) async {
    final http.Response res = await _client
        .post(
          _uri('/orders'),
          headers: _headers,
          body: jsonEncode(<String, dynamic>{
            'items': items
                .map((CartItem i) => <String, dynamic>{
                      'productId': i.product.id,
                      'quantity': i.quantity,
                      if (i.variant != null) 'variantId': i.variant!.id,
                      if (i.variant != null) 'variantLabel': i.variant!.label,
                      'unitPrice': i.unitPrice,
                    })
                .toList(),
            'address': address,
            'contactName': contactName,
            'contactPhone': contactPhone,
            'paymentMethod': paymentMethod,
            'deliveryOption': deliveryOption,
            if (couponCode != null && couponCode.isNotEmpty)
              'couponCode': couponCode,
            'discount': discount,
            'deliveryCharge': deliveryCharge,
            if (scheduledAt != null) 'scheduledAt': scheduledAt,
          }),
        )
        .timeout(const Duration(seconds: 8));
    final dynamic data = _decode(res);
    if (data is Map) {
      return OrderModel.fromJson(Map<String, dynamic>.from(data));
    }
    throw Exception('Order response samajh nahi aaya');
  }

  Future<List<OrderModel>> fetchOrders() async {
    final http.Response res = await _client
        .get(_uri('/orders'), headers: _headers)
        .timeout(const Duration(seconds: 5));
    return _asList(_decode(res)).map(OrderModel.fromJson).toList();
  }

  /// Order ki live tracking: status, steps (time ke saath), partner,
  /// truck/store/ghar ki location, ETA aur route.
  /// GET /orders/:id/tracking (base /api/v1 pehle se hai).
  /// Fail ho to exception; caller demo simulation chalata hai.
  Future<OrderTracking> fetchOrderTracking(String orderId) async {
    final http.Response res = await _client
        .get(_uri('/orders/${Uri.encodeComponent(orderId)}/tracking'),
            headers: _headers)
        .timeout(const Duration(seconds: 4));
    final dynamic data = _decode(res);
    if (data is Map) {
      return OrderTracking.fromJson(Map<String, dynamic>.from(data));
    }
    throw Exception('Tracking response samajh nahi aaya');
  }

  /// Backend booking ko model mein badlo; demo expert list se
  /// service mil jaye to usi ka naam/icon wala expert lagta hai.
  ServiceBooking _bookingFromJson(Map<String, dynamic> j) {
    ExpertService? svc;
    for (final ExpertService s in demoServices) {
      if (s.id == (j['serviceId'] ?? '').toString()) {
        svc = s;
        break;
      }
    }
    return ServiceBooking.fromJson(j, service: svc);
  }

  /// Booking banao; backend wali booking (asli id + PENDING status)
  /// wapas milti hai, taaki baad ki polling usi id ko update kare.
  Future<ServiceBooking> createServiceBooking(
      Map<String, dynamic> payload) async {
    final http.Response res = await _client
        .post(_uri('/services/bookings'),
            headers: _headers, body: jsonEncode(payload))
        .timeout(const Duration(seconds: 5));
    final dynamic data = _decode(res);
    if (data is Map) {
      return _bookingFromJson(Map<String, dynamic>.from(data));
    }
    throw Exception('Booking response samajh nahi aaya');
  }

  /// Meri bookings backend se (status ke saath). Polling ke liye.
  /// Fail ho to exception; caller demo/local bookings rakhta hai.
  Future<List<ServiceBooking>> fetchServiceBookings() async {
    final http.Response res = await _client
        .get(_uri('/services/bookings'), headers: _headers)
        .timeout(const Duration(seconds: 5));
    return _asList(_decode(res)).map(_bookingFromJson).toList();
  }

  Future<void> suggestProduct(Map<String, dynamic> payload) async {
    final http.Response res = await _client
        .post(_uri('/products/suggest'),
            headers: _headers, body: jsonEncode(payload))
        .timeout(const Duration(seconds: 5));
    _decode(res);
  }

  /// Quote request bhejo; backend wali request (asli id + status)
  /// wapas milti hai, taaki polling usi par price reply dikhaye.
  Future<QuoteRequest> createQuote(Map<String, dynamic> payload) async {
    final http.Response res = await _client
        .post(_uri('/quotes'), headers: _headers, body: jsonEncode(payload))
        .timeout(const Duration(seconds: 5));
    final dynamic data = _decode(res);
    if (data is Map) {
      return QuoteRequest.fromJson(Map<String, dynamic>.from(data));
    }
    throw Exception('Quote response samajh nahi aaya');
  }

  /// Meri quote requests backend se (status + supplier price ke
  /// saath). Polling ke liye; fail ho to caller local list rakhta hai.
  Future<List<QuoteRequest>> fetchQuotes() async {
    final http.Response res = await _client
        .get(_uri('/quotes'), headers: _headers)
        .timeout(const Duration(seconds: 5));
    return _asList(_decode(res)).map(QuoteRequest.fromJson).toList();
  }
}
