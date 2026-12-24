import 'package:flutter/foundation.dart' hide Category;

import 'api_service.dart';
import 'demo_data.dart';
import 'models.dart';

/// Poori app ka state. ChangeNotifier based hai, koi extra package nahi.
/// Shuru mein demo data loaded rehta hai; API se data aa jaye to replace
/// ho jata hai. API fail ho to demo data hi chalta rehta hai.
class AppState extends ChangeNotifier {
  final ApiService api = ApiService();

  List<Category> categories = List<Category>.from(demoCategories);
  List<Supplier> suppliers = List<Supplier>.from(demoSuppliers);
  List<Product> products = List<Product>.from(demoProducts);
  List<OrderModel> orders = List<OrderModel>.from(demoOrders);

  final Map<String, int> _cart = <String, int>{};
  final List<Map<String, dynamic>> quotes = <Map<String, dynamic>>[];
  final List<ServiceBooking> bookings = <ServiceBooking>[];
  int _bookingCounter = 5001;

  String userName = 'Splyzo Customer';
  String phone = '';
  String site = 'Lal Bazar';
  bool usingDemoData = true;
  int _orderCounter = 10249;

  /// Backend se fresh data lane ki koshish. Fail ho to demo data rehta hai.
  Future<void> loadRemote() async {
    try {
      final List<Category> cats = await api.fetchCategories();
      final List<Supplier> sups = await api.fetchSuppliers();
      final List<Product> prods = await api.fetchProducts();
      if (cats.length >= demoCategories.length) categories = cats;
      if (sups.isNotEmpty) suppliers = sups;
      if (prods.length >= demoProducts.length) products = prods;
      if (cats.isNotEmpty || sups.isNotEmpty || prods.isNotEmpty) {
        usingDemoData = false;
        notifyListeners();
      }
    } catch (_) {
      // Demo fallback: kuch mat karo, demo data already loaded hai.
    }
  }

  Product? productById(String id) {
    for (final Product p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  Supplier? supplierById(String id) {
    for (final Supplier s in suppliers) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<Product> productsOfSupplier(String supplierId) =>
      products.where((Product p) => p.supplierId == supplierId).toList();

  List<Product> productsOfCategory(String categoryId) =>
      products.where((Product p) => p.categoryId == categoryId).toList();

  // ---- Cart ----
  List<CartItem> get cartItems {
    final List<CartItem> items = <CartItem>[];
    _cart.forEach((String id, int qty) {
      final Product? p = productById(id);
      if (p != null && qty > 0) {
        items.add(CartItem(product: p, quantity: qty));
      }
    });
    return items;
  }

  int get cartCount => _cart.values.fold<int>(0, (int sum, int q) => sum + q);

  double get cartSubtotal =>
      cartItems.fold<double>(0, (double sum, CartItem i) => sum + i.total);

  int quantityOf(String productId) => _cart[productId] ?? 0;

  void addToCart(Product product, [int qty = 1]) {
    if (!product.inStock) return;
    _cart[product.id] = quantityOf(product.id) + qty;
    notifyListeners();
  }

  void setQuantity(Product product, int qty) {
    if (qty <= 0) {
      _cart.remove(product.id);
    } else {
      _cart[product.id] = qty;
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  // ---- Orders ----
  Future<OrderModel> placeOrder({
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
    final List<CartItem> items = cartItems;
    final double total = cartSubtotal - discount + deliveryCharge;
    final String title = items.isEmpty
        ? 'Building materials'
        : items.map((CartItem i) => i.product.name).take(2).join(' + ');
    OrderModel order;
    try {
      order = await api.createOrder(
        items: items,
        address: address,
        contactName: contactName,
        contactPhone: contactPhone,
        paymentMethod: paymentMethod,
        deliveryOption: deliveryOption,
        couponCode: couponCode,
        discount: discount,
        deliveryCharge: deliveryCharge,
        scheduledAt: scheduledAt,
      );
      if (order.id.isEmpty || order.total == 0) {
        order = _localOrder(title, total, address, items);
      }
    } catch (_) {
      order = _localOrder(title, total, address, items);
    }
    orders = <OrderModel>[order, ...orders];
    _cart.clear();
    notifyListeners();
    return order;
  }

  OrderModel _localOrder(
      String title, double total, String address, List<CartItem> items) {
    return OrderModel(
      id: 'SPZ-${_orderCounter++}',
      title: title,
      total: total,
      status: 'PLACED',
      address: address,
      dateLabel: 'Today',
      itemTypes: items.length,
      items: List<CartItem>.from(items),
    );
  }

  /// Purane order ke items cart mein wapas daalo. Kitne items add hue,
  /// wo return karta hai. Demo orders mein items save nahi hote, isliye
  /// title se product match karke bhi try karta hai.
  int reorder(OrderModel order) {
    int added = 0;
    if (order.items.isNotEmpty) {
      for (final CartItem item in order.items) {
        if (item.product.inStock) {
          addToCart(item.product, item.quantity);
          added++;
        }
      }
      return added;
    }
    final List<String> parts = order.title.split('+');
    for (final String part in parts) {
      final String name = part.trim().toLowerCase();
      for (final Product p in products) {
        if (p.inStock && p.name.toLowerCase() == name) {
          addToCart(p, name.contains('brick') ? 50 : 2);
          added++;
          break;
        }
      }
    }
    return added;
  }

  Future<ServiceBooking> bookService({
    required ExpertService service,
    required String dateLabel,
    required String timeSlot,
    required String address,
    required String note,
  }) async {
    final ServiceBooking booking = ServiceBooking(
      id: 'SVC-${_bookingCounter++}',
      service: service,
      dateLabel: dateLabel,
      timeSlot: timeSlot,
      address: address,
      note: note,
    );
    bookings.insert(0, booking);
    try {
      await api.createServiceBooking(<String, dynamic>{
        'serviceId': service.id,
        'serviceName': service.name,
        'date': dateLabel,
        'timeSlot': timeSlot,
        'address': address,
        'note': note,
        'visitCharge': service.visitCharge,
      });
    } catch (_) {
      // Demo mode: booking local save ho gayi hai.
    }
    notifyListeners();
    return booking;
  }

  // ---- Bulk quote ----
  Future<void> submitQuote(Map<String, dynamic> payload) async {
    quotes.add(payload);
    try {
      await api.createQuote(payload);
    } catch (_) {
      // Demo mode: quote local save ho gaya hai.
    }
    notifyListeners();
  }

  void updateProfile({String? name, String? siteName, String? phoneNumber}) {
    if (name != null && name.trim().isNotEmpty) userName = name.trim();
    if (siteName != null && siteName.trim().isNotEmpty) {
      site = siteName.trim();
    }
    if (phoneNumber != null && phoneNumber.trim().isNotEmpty) {
      phone = phoneNumber.trim();
    }
    notifyListeners();
  }
}
