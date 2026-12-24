import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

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
    final String clean =
        baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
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

  Future<List<Product>> fetchProducts({
    String? search,
    String? categoryId,
    String? supplierId,
    bool? inStock,
  }) async {
    final Map<String, String> q = <String, String>{
      if (search != null && search.isNotEmpty) 'search': search,
      if (categoryId != null && categoryId.isNotEmpty)
        'categoryId': categoryId,
      if (supplierId != null && supplierId.isNotEmpty)
        'supplierId': supplierId,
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
                    })
                .toList(),
            'address': address,
            'contactName': contactName,
            'contactPhone': contactPhone,
            'paymentMethod': paymentMethod,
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

  Future<void> createQuote(Map<String, dynamic> payload) async {
    final http.Response res = await http
        .post(_uri('/quotes'), headers: _headers, body: jsonEncode(payload))
        .timeout(const Duration(seconds: 5));
    _decode(res);
  }
}
