import 'package:flutter/foundation.dart' hide Category;

import 'api_service.dart';
import 'demo_data.dart';
import 'location_service.dart';
import 'models.dart';

/// Bookings/quotes backend se lane wale function (test mein fake
/// de sakte hain, asal app mein ApiService wale chalte hain).
typedef ServiceBookingsFetcher = Future<List<ServiceBooking>> Function();
typedef QuotesFetcher = Future<List<QuoteRequest>> Function();

/// Poori app ka state. ChangeNotifier based hai, koi extra package nahi.
/// Shuru mein demo data loaded rehta hai; API se data aa jaye to replace
/// ho jata hai. API fail ho to demo data hi chalta rehta hai.
class AppState extends ChangeNotifier {
  final ApiService api;
  final ServiceBookingsFetcher? _bookingsFetcher;
  final QuotesFetcher? _quotesFetcher;

  AppState(
      {ApiService? api,
      ServiceBookingsFetcher? bookingsFetcher,
      QuotesFetcher? quotesFetcher})
      : api = api ?? ApiService(),
        _bookingsFetcher = bookingsFetcher,
        _quotesFetcher = quotesFetcher;

  List<Category> categories = List<Category>.from(demoCategories);

  /// Popular categories pehle (alphabetical nahi): Cement, Bricks, Steel,
  /// Sand, Paint, Electrical, Plumbing, Tiles, phir baaki.
  static const List<String> popularCategoryOrder = <String>[
    'cement',
    'bricks',
    'steel',
    'sand',
    'building-materials',
    'paint',
    'electrical',
    'plumbing',
    'tiles',
    'plywood',
    'false-ceiling',
    'adhesive',
    'lights',
    'hardware',
    'sanitary',
    'waterproofing',
    'tools',
    'tile-chemical',
    'appliances',
  ];

  /// Rank id se bhi aur naam se bhi milta hai, taaki backend ki
  /// 'cat-cement' jaisi id ya 'Paint' jaisa naam aaye tab bhi
  /// popular order kabhi alphabetical na ho jaye.
  static int categoryRank(Category c) {
    final String id = c.id.toLowerCase().replaceFirst('cat-', '');
    final int byId = popularCategoryOrder.indexOf(id);
    if (byId >= 0) return byId;
    final String name = c.name.toLowerCase();
    final String flatName = name.replaceAll(' ', '');
    for (int i = 0; i < popularCategoryOrder.length; i++) {
      final String key = popularCategoryOrder[i].replaceAll('-', ' ');
      if (name.contains(key) ||
          flatName.contains(key.replaceAll(' ', '')) ||
          name.contains(key.split(' ').first) ||
          id.contains(popularCategoryOrder[i])) {
        return i;
      }
    }
    return 999;
  }

  static List<Category> sortCategoriesPopular(List<Category> cats) {
    final List<Category> out = List<Category>.from(cats);
    out.sort((Category a, Category b) {
      final int r = categoryRank(a).compareTo(categoryRank(b));
      return r != 0 ? r : a.name.compareTo(b.name);
    });
    return out;
  }

  List<SubCategory> subCategories = List<SubCategory>.from(demoSubCategories);
  List<Supplier> suppliers = List<Supplier>.from(demoSuppliers);
  List<Product> products = List<Product>.from(demoProducts);
  List<OrderModel> orders = List<OrderModel>.from(demoOrders);

  /// Cart key: productId ya productId::variantId (variant alag line banta hai).
  final Map<String, int> _cart = <String, int>{};
  final Map<String, ProductVariant> _cartVariants = <String, ProductVariant>{};
  final Map<String, ProductVariant> _lastVariant = <String, ProductVariant>{};
  final List<Map<String, dynamic>> productSuggestions =
      <Map<String, dynamic>>[];
  List<String> savedAddresses = <String>[
    'Lal Bazar',
    'Station Road Site',
    'Market Road Home',
  ];

  /// Meri quote requests + expert bookings. Backend se refresh hoti
  /// hain (screen khulne par + har 10 sec polling); backend band ho
  /// to local/demo wali hi dikhti rehti hain.
  List<QuoteRequest> quotes = <QuoteRequest>[];
  List<ServiceBooking> bookings = <ServiceBooking>[];
  int _bookingCounter = 5001;
  int _quoteCounter = 5001;
  bool _refreshingBookings = false;
  bool _refreshingQuotes = false;

  // ---- Location (app ka main concept: nearby suppliers) ----
  final LocationService locationService = LocationService();
  LocationStatus locationStatus = LocationStatus.unknown;
  double? userLatitude;
  double? userLongitude;
  String locationLabel = '';
  bool locationPromptShown = false;

  bool get hasUserLocation => userLatitude != null && userLongitude != null;

  /// Suppliers hamesha distance ke order mein, sabse nazdeek pehle.
  List<Supplier> get suppliersByDistance {
    final List<Supplier> out = List<Supplier>.from(suppliers);
    out.sort((Supplier a, Supplier b) => a.distanceKm.compareTo(b.distanceKm));
    return out;
  }

  /// Current location mil gayi: header area badlo, har supplier ki asli
  /// distance calculate karo, suppliers aur items nazdeek pehle sort karo.
  /// Backend ke suppliers ke paas lat/lng ho to wahi use hota hai; demo
  /// suppliers ko user ke aas-paas relative offset par rakha jata hai.
  void applyUserLocation(double lat, double lng, String label) {
    userLatitude = lat;
    userLongitude = lng;
    locationLabel = label;
    locationStatus = LocationStatus.granted;
    if (label.isNotEmpty) site = label;
    suppliers = _withDistances(suppliers, lat, lng);
    _sortProductsBySupplierDistance();
    notifyListeners();
    _refreshNearbyFromBackend(lat, lng);
  }

  List<Supplier> _withDistances(List<Supplier> list, double lat, double lng) {
    final List<Supplier> out = <Supplier>[];
    for (int i = 0; i < list.length; i++) {
      final Supplier s = list[i];
      double sLat;
      double sLng;
      if (s.latitude != null && s.longitude != null) {
        sLat = s.latitude!;
        sLng = s.longitude!;
      } else {
        final List<double> off =
            demoSupplierOffsets[i % demoSupplierOffsets.length];
        sLat = lat + off[0];
        sLng = lng + off[1];
      }
      final double dist = haversineKm(lat, lng, sLat, sLng);
      out.add(s.copyWith(
        latitude: sLat,
        longitude: sLng,
        distanceKm: double.parse(dist.toStringAsFixed(2)),
      ));
    }
    out.sort((Supplier a, Supplier b) => a.distanceKm.compareTo(b.distanceKm));
    return out;
  }

  /// Items bhi sabse paas wale supplier ke pehle dikhen; ek hi supplier
  /// ke items ka purana order bana rehta hai (stable sort).
  void _sortProductsBySupplierDistance() {
    final Map<String, double> distBySupplier = <String, double>{
      for (final Supplier s in suppliers) s.id: s.distanceKm,
    };
    final List<MapEntry<int, Product>> indexed = <MapEntry<int, Product>>[
      for (int i = 0; i < products.length; i++)
        MapEntry<int, Product>(i, products[i]),
    ];
    indexed.sort((MapEntry<int, Product> a, MapEntry<int, Product> b) {
      final double da =
          distBySupplier[a.value.supplierId] ?? a.value.supplierDistanceKm;
      final double db =
          distBySupplier[b.value.supplierId] ?? b.value.supplierDistanceKm;
      final int c = da.compareTo(db);
      return c != 0 ? c : a.key.compareTo(b.key);
    });
    products = indexed.map((MapEntry<int, Product> e) {
      final Product p = e.value;
      final double? d = distBySupplier[p.supplierId];
      return d == null ? p : p.copyWith(supplierDistanceKm: d);
    }).toList();
  }

  Future<void> _refreshNearbyFromBackend(double lat, double lng) async {
    try {
      final List<Supplier> nearby = await api.fetchNearbySuppliers(lat, lng);
      if (nearby.isEmpty) return;
      // Backend supplier par photo na ho to demo wali real photo rakho.
      suppliers = _withDistances(
          nearby.map((Supplier s) {
            if (s.imageUrl.isNotEmpty) return s;
            for (final Supplier d in demoSuppliers) {
              if (d.name.toLowerCase() == s.name.toLowerCase()) {
                return s.copyWith(imageUrl: d.imageUrl);
              }
            }
            return s;
          }).toList(),
          lat,
          lng);
      usingDemoData = false;
      _sortProductsBySupplierDistance();
      notifyListeners();
    } catch (_) {
      // Backend band hai: demo suppliers user ke aas-paas hi rahenge.
    }
  }

  /// Permission nahi mili: app Lal Bazar demo location par chalti rehti
  /// hai, sirf status yaad rakho taaki banner/settings dikha saken.
  void setLocationStatus(LocationStatus status) {
    locationStatus = status;
    notifyListeners();
  }

  /// Location dobara fetch karo (refresh button / banner se).
  Future<LocationResult> refreshLocation() async {
    setLocationStatus(LocationStatus.fetching);
    final LocationResult r = await locationService.requestAndFetch();
    if (r.status == LocationStatus.granted && r.location != null) {
      applyUserLocation(
          r.location!.latitude, r.location!.longitude, r.location!.label);
    } else {
      setLocationStatus(r.status);
    }
    return r;
  }

  String userName = 'Splyzo Customer';
  String userEmail = '';
  String phone = '';
  String site = 'Lal Bazar';
  bool usingDemoData = true;
  bool isLoading = false;
  int _orderCounter = 10249;

  /// Backend se fresh data lane ki koshish. Fail ho to demo data rehta hai.
  Future<void> loadRemote() async {
    isLoading = true;
    notifyListeners();
    try {
      final List<Category> cats = await api.fetchCategories();
      final List<Supplier> sups = hasUserLocation
          ? await api.fetchNearbySuppliers(userLatitude!, userLongitude!)
          : await api.fetchSuppliers();
      final List<Product> prods = await api.fetchProducts();
      if (cats.length >= demoCategories.length) {
        // Backend category par image na ho to demo real photo laga do.
        categories = sortCategoriesPopular(cats.map((Category c) {
          if (c.imageUrl.isNotEmpty) return c;
          for (final Category d in demoCategories) {
            if (d.id == c.id || d.name.toLowerCase() == c.name.toLowerCase()) {
              return Category(id: c.id, name: c.name, imageUrl: d.imageUrl);
            }
          }
          return c;
        }).toList());
      }
      if (sups.isNotEmpty) {
        suppliers = hasUserLocation
            ? _withDistances(sups, userLatitude!, userLongitude!)
            : sups;
      }
      if (prods.length >= demoProducts.length) {
        // Backend product par image/subcategory na ho to category ki
        // real photo aur pehli subcategory jod do, taaki card khaali na dikhe.
        products = prods.map((Product pr) {
          String img = pr.imageUrl;
          if (img.isEmpty) {
            for (final Category d in demoCategories) {
              if (d.id == pr.categoryId ||
                  d.name.toLowerCase() == pr.categoryName.toLowerCase()) {
                img = d.imageUrl;
                break;
              }
            }
          }
          String subId = pr.subcategoryId;
          String subName = pr.subcategoryName;
          if (subId.isEmpty) {
            final List<SubCategory> subs = subCategoriesOf(pr.categoryId);
            if (subs.isNotEmpty) {
              subId = subs.first.id;
              subName = subs.first.name;
            }
          }
          return pr.copyWith(
              imageUrl: img, subcategoryId: subId, subcategoryName: subName);
        }).toList();
      }
      if (cats.isNotEmpty || sups.isNotEmpty || prods.isNotEmpty) {
        usingDemoData = false;
        notifyListeners();
      }
    } catch (_) {
      // Demo fallback: kuch mat karo, demo data already loaded hai.
    } finally {
      isLoading = false;
      notifyListeners();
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

  List<SubCategory> subCategoriesOfCategory(String categoryId) => subCategories
      .where((SubCategory s) => s.categoryId == categoryId)
      .toList();

  List<Product> productsOfSubCategory(String subcategoryId) =>
      products.where((Product p) => p.subcategoryId == subcategoryId).toList();

  // ---- Cart ----
  String _cartKey(String productId, ProductVariant? variant) =>
      variant == null ? productId : '$productId::${variant.id}';

  List<CartItem> get cartItems {
    final List<CartItem> items = <CartItem>[];
    _cart.forEach((String key, int qty) {
      final String productId = key.split('::').first;
      final Product? p = productById(productId);
      if (p != null && qty > 0) {
        items.add(
            CartItem(product: p, quantity: qty, variant: _cartVariants[key]));
      }
    });
    return items;
  }

  int get cartCount => _cart.values.fold<int>(0, (int sum, int q) => sum + q);

  /// Cart mein kitni alag lines hain (View Cart pill ke "X Items" ke liye
  /// total quantity hi dikhate hain, ye types ke liye hai).
  int get cartItemTypes => cartItems.length;

  double get cartSubtotal =>
      cartItems.fold<double>(0, (double sum, CartItem i) => sum + i.total);

  /// Product ki total quantity (saare variants milakar).
  int quantityOf(String productId) {
    int total = 0;
    _cart.forEach((String key, int qty) {
      if (key == productId || key.startsWith('$productId::')) total += qty;
    });
    return total;
  }

  int quantityOfVariant(String productId, ProductVariant? variant) =>
      _cart[_cartKey(productId, variant)] ?? 0;

  ProductVariant? lastVariantOf(String productId) => _lastVariant[productId];

  /// Card/detail par dikhne wala variant — ek hi sach har screen par.
  /// Cart mein jo pack hai wahi pehle dikhta hai (last chuna hua pehle),
  /// cart khaali ho to last chuna, warna product ka default pack.
  ProductVariant? displayVariant(Product product) {
    if (product.variants.isEmpty) return null;
    final ProductVariant? last = _lastVariant[product.id];
    if (last != null && quantityOfVariant(product.id, last) > 0) return last;
    for (final ProductVariant v in product.variants) {
      if (quantityOfVariant(product.id, v) > 0) return v;
    }
    return last ?? product.defaultVariant;
  }

  /// Display variant ki cart quantity — home/category/supplier card ka
  /// stepper yahi dikhata hai, detail par bhi yahi quantity aati hai.
  int displayQuantity(Product product) =>
      quantityOfVariant(product.id, displayVariant(product));

  /// Dusre packs mein cart mein kitna hai (card par chhota note dikhane ke liye).
  int otherVariantQuantity(Product product) =>
      quantityOf(product.id) - displayQuantity(product);

  void addToCart(Product product, [int qty = 1, ProductVariant? variant]) {
    if (!product.inStock) return;
    final ProductVariant? v = variant ?? displayVariant(product);
    if (v != null) _lastVariant[product.id] = v;
    final String key = _cartKey(product.id, v);
    if (v != null) _cartVariants[key] = v;
    _cart[key] = (_cart[key] ?? 0) + qty;
    notifyListeners();
  }

  /// Quantity set karo. Variant na diya jaye to display variant use
  /// hota hai, taaki card stepper wahi line badle jo card par dikh rahi hai.
  void setQuantity(Product product, int qty, [ProductVariant? variant]) {
    final ProductVariant? v = variant ?? displayVariant(product);
    if (v != null) _lastVariant[product.id] = v;
    final String key = _cartKey(product.id, v);
    if (qty <= 0) {
      _cart.remove(key);
      _cartVariants.remove(key);
    } else {
      if (v != null) _cartVariants[key] = v;
      _cart[key] = qty;
    }
    notifyListeners();
  }

  void setCartItemQuantity(CartItem item, int qty) =>
      setQuantity(item.product, qty, item.variant);

  void clearCart() {
    _cart.clear();
    _cartVariants.clear();
    notifyListeners();
  }

  // ---- Address / Suggest a product ----
  void selectAddress(String address) {
    final String a = address.trim();
    if (a.isEmpty) return;
    if (!savedAddresses.contains(a)) {
      savedAddresses = <String>[a, ...savedAddresses];
    }
    site = a;
    notifyListeners();
  }

  Future<void> suggestProduct(Map<String, dynamic> payload) async {
    productSuggestions.add(payload);
    try {
      await api.suggestProduct(payload);
    } catch (_) {
      // Demo mode: suggestion local save ho gaya hai.
    }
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
          addToCart(item.product, item.quantity, item.variant);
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
          addToCart(
              p,
              p.variants.isEmpty && name.contains('brick')
                  ? 50
                  : (p.variants.isEmpty ? 2 : 1));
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
    ServiceBooking booking = ServiceBooking(
      id: 'SVC-${_bookingCounter++}',
      service: service,
      dateLabel: dateLabel,
      timeSlot: timeSlot,
      address: address,
      note: note,
    );
    bookings = <ServiceBooking>[booking, ...bookings];
    notifyListeners();
    try {
      // Backend contract: serviceId, address, contactName,
      // contactPhone zaroori; date/time preferredDate/Time mein.
      final ServiceBooking saved =
          await api.createServiceBooking(<String, dynamic>{
        'serviceId': service.id,
        'address': address,
        'contactName': userName,
        'contactPhone': phone,
        'preferredDate': dateLabel,
        'preferredTime': timeSlot,
        'note': note,
      });
      if (saved.id.isNotEmpty) {
        // Local demo id ki jagah backend wali booking (asli id +
        // status), taaki polling usi ko live update kare.
        final String localId = booking.id;
        booking = saved;
        bookings = bookings
            .map((ServiceBooking b) => b.id == localId ? saved : b)
            .toList();
        notifyListeners();
      }
    } catch (_) {
      // Demo mode: booking local save ho gayi hai, waise hi dikhegi.
    }
    return booking;
  }

  /// Meri bookings backend se refresh karo. Backend wali list sach
  /// hai (status wahi se update hota hai); jo local demo booking
  /// backend tak gayi hi nahi (SVC- id) wo neeche bani rehti hai.
  /// Backend band ho to kuch nahi badalta, demo bookings waise hi.
  /// True = backend se fresh list aayi.
  Future<bool> refreshBookings() async {
    if (_refreshingBookings) return false;
    _refreshingBookings = true;
    try {
      final ServiceBookingsFetcher fetch =
          _bookingsFetcher ?? api.fetchServiceBookings;
      final List<ServiceBooking> remote = await fetch();
      final Set<String> remoteIds =
          remote.map((ServiceBooking b) => b.id).toSet();
      final List<ServiceBooking> localOnly = bookings
          .where((ServiceBooking b) =>
              b.id.startsWith('SVC-') && !remoteIds.contains(b.id))
          .toList();
      final List<ServiceBooking> merged = <ServiceBooking>[
        ...remote,
        ...localOnly,
      ];
      if (_bookingsSignature(merged) != _bookingsSignature(bookings)) {
        bookings = merged;
        notifyListeners();
      }
      return true;
    } catch (_) {
      // Backend band hai: demo/local bookings waise hi rahenge.
      return false;
    } finally {
      _refreshingBookings = false;
    }
  }

  String _bookingsSignature(List<ServiceBooking> list) => list
      .map((ServiceBooking b) =>
          '${b.id}|${b.status}|${b.dateLabel}|${b.timeSlot}|${b.address}')
      .join(';');

  // ---- Bulk quote ----
  /// Quote request bhejo. Screen wala payload (category, "200 bags"
  /// jaisi quantity, deliverySite, notes) backend ke format
  /// (material, quantity number, unit, deliveryAddress, note) mein
  /// badal kar bheja jata hai. Backend band ho to local request
  /// PENDING status ke saath list mein dikhti rehti hai.
  Future<QuoteRequest> submitQuote(Map<String, dynamic> payload) async {
    final String material =
        (payload['material'] ?? payload['category'] ?? 'Material').toString();
    final String rawQty = (payload['quantity'] ?? '').toString().trim();
    final RegExpMatch? m =
        RegExp(r'^([\d]+(?:\.\d+)?)\s*(.*)$').firstMatch(rawQty);
    final double quantity = m == null ? 0 : (double.tryParse(m.group(1)!) ?? 0);
    String unit = (payload['unit'] ?? '').toString().trim();
    if (unit.isEmpty && m != null) unit = (m.group(2) ?? '').trim();
    final String address =
        (payload['deliveryAddress'] ?? payload['deliverySite'] ?? '')
            .toString();
    String note = (payload['note'] ?? payload['notes'] ?? '').toString();
    final String? preferredDate = payload['preferredDate']?.toString();
    if (preferredDate != null && preferredDate.isNotEmpty) {
      final DateTime? d = DateTime.tryParse(preferredDate);
      final String label =
          d == null ? preferredDate : '${d.day}/${d.month}/${d.year}';
      note = note.isEmpty
          ? 'Preferred delivery date: $label'
          : '$note (Preferred delivery date: $label)';
    }
    QuoteRequest quote = QuoteRequest(
      id: 'local-quote-${_quoteCounter++}',
      material: material,
      quantity: quantity,
      unit: unit,
      note: note,
      deliveryAddress: address,
    );
    quotes = <QuoteRequest>[quote, ...quotes];
    notifyListeners();
    try {
      final QuoteRequest saved = await api.createQuote(<String, dynamic>{
        'material': material,
        'quantity': quantity,
        if (unit.isNotEmpty) 'unit': unit,
        'note': note,
        'deliveryAddress': address,
      });
      if (saved.id.isNotEmpty) {
        final String localId = quote.id;
        quote = saved;
        quotes = quotes
            .map((QuoteRequest q) => q.id == localId ? saved : q)
            .toList();
        notifyListeners();
      }
    } catch (_) {
      // Demo mode: quote local save ho gaya hai, PENDING dikhega.
    }
    return quote;
  }

  /// Meri quote requests backend se refresh karo: status aur price
  /// reply (supplierPrice) wahi se update hota hai. Local demo
  /// request (backend tak nahi gayi) neeche bani rehti hai.
  /// Backend band ho to list waise hi. True = fresh list aayi.
  Future<bool> refreshQuotes() async {
    if (_refreshingQuotes) return false;
    _refreshingQuotes = true;
    try {
      final QuotesFetcher fetch = _quotesFetcher ?? api.fetchQuotes;
      final List<QuoteRequest> remote = await fetch();
      final Set<String> remoteIds =
          remote.map((QuoteRequest q) => q.id).toSet();
      final List<QuoteRequest> localOnly = quotes
          .where((QuoteRequest q) =>
              q.id.startsWith('local-quote-') && !remoteIds.contains(q.id))
          .toList();
      final List<QuoteRequest> merged = <QuoteRequest>[
        ...remote,
        ...localOnly,
      ];
      if (_quotesSignature(merged) != _quotesSignature(quotes)) {
        quotes = merged;
        notifyListeners();
      }
      return true;
    } catch (_) {
      // Backend band hai: local quote requests waise hi rahengi.
      return false;
    } finally {
      _refreshingQuotes = false;
    }
  }

  String _quotesSignature(List<QuoteRequest> list) => list
      .map((QuoteRequest q) =>
          '${q.id}|${q.status}|${q.supplierPrice}|${q.supplierMessage}')
      .join(';');

  void updateProfile(
      {String? name, String? email, String? siteName, String? phoneNumber}) {
    if (name != null && name.trim().isNotEmpty) userName = name.trim();
    if (email != null && email.trim().isNotEmpty) userEmail = email.trim();
    if (siteName != null && siteName.trim().isNotEmpty) {
      site = siteName.trim();
    }
    if (phoneNumber != null && phoneNumber.trim().isNotEmpty) {
      phone = phoneNumber.trim();
    }
    notifyListeners();
  }
}
