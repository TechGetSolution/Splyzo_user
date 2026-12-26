import 'dart:convert';

import 'package:http/http.dart' as http;

import 'demo_data.dart';
import 'models.dart';
import 'tracking.dart';

/// Splyzo API service. Contract: docs/MASTER_PLAN.md (base /api/v1).
/// Base URL --dart-define=API_BASE_URL se aata hai.
/// Har method fail hone par exception throw karta hai; caller demo data
/// fallback use karta hai, taaki backend band ho to bhi app chale.
class ApiService {
  final String baseUrl;
  String? token;

  ApiService({String? baseUrl})
      : baseUrl = baseUrl ??
            const String.fromEnvironment(
              'API_BASE_URL',
              defaultValue: 'http://10.0.2.2:4000/api/v1',
            );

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

  dynamic _decode(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('API error ${res.statusCode}');
    }
    final dynamic body = jsonDecode(res.body);
    if (body is Map && body.containsKey('data')) return body['data'];
    return body;
  }

  List<Map<String, dynamic>> _asList(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map>()
          .map((Map e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  Future<void> requestOtp(String phone) async {
    final http.Response res = await http
        .post(
          _uri('/auth/request-otp'),
          headers: _headers,
          body: jsonEncode(<String, dynamic>{
            'phone': phone,
            'role': 'customer',
          }),
        )
        .timeout(const Duration(seconds: 5));
    _decode(res);
  }

  /// Returns true agar backend ne OTP verify kar diya.
  Future<bool> verifyOtp(String phone, String otp, {String? name}) async {
    final http.Response res = await http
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
    final dynamic data = _decode(res);
    if (data is Map && data['token'] != null) {
      token = data['token'].toString();
    }
    return true;
  }

  Future<List<Category>> fetchCategories() async {
    final http.Response res = await http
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
    final http.Response res = await http
        .get(_uri('/suppliers', q.isEmpty ? null : q), headers: _headers)
        .timeout(const Duration(seconds: 5));
    return _asList(_decode(res)).map(Supplier.fromJson).toList();
  }

  /// User ki current location ke paas wale suppliers, distance ke order mein.
  Future<List<Supplier>> fetchNearbySuppliers(double lat, double lng,
      {double radiusKm = 15}) async {
    final http.Response res = await http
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
    final http.Response res = await http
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
    final http.Response res = await http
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
    final http.Response res = await http
        .get(_uri('/orders'), headers: _headers)
        .timeout(const Duration(seconds: 5));
    return _asList(_decode(res)).map(OrderModel.fromJson).toList();
  }

  /// Order ki live tracking: status, steps (time ke saath), partner,
  /// truck/store/ghar ki location, ETA aur route.
  /// GET /orders/:id/tracking (base /api/v1 pehle se hai).
  /// Fail ho to exception; caller demo simulation chalata hai.
  Future<OrderTracking> fetchOrderTracking(String orderId) async {
    final http.Response res = await http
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
    final http.Response res = await http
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
    final http.Response res = await http
        .get(_uri('/services/bookings'), headers: _headers)
        .timeout(const Duration(seconds: 5));
    return _asList(_decode(res)).map(_bookingFromJson).toList();
  }

  Future<void> suggestProduct(Map<String, dynamic> payload) async {
    final http.Response res = await http
        .post(_uri('/products/suggest'),
            headers: _headers, body: jsonEncode(payload))
        .timeout(const Duration(seconds: 5));
    _decode(res);
  }

  /// Quote request bhejo; backend wali request (asli id + status)
  /// wapas milti hai, taaki polling usi par price reply dikhaye.
  Future<QuoteRequest> createQuote(Map<String, dynamic> payload) async {
    final http.Response res = await http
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
    final http.Response res = await http
        .get(_uri('/quotes'), headers: _headers)
        .timeout(const Duration(seconds: 5));
    return _asList(_decode(res)).map(QuoteRequest.fromJson).toList();
  }
}
