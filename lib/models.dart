double _toDouble(dynamic v, [double fallback = 0]) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

int _toInt(dynamic v, [int fallback = 0]) {
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

class Category {
  final String id;
  final String name;
  final String imageUrl;
  const Category({required this.id, required this.name, this.imageUrl = ''});

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        id: (j['id'] ?? j['_id'] ?? '').toString(),
        name: (j['name'] ?? 'Category').toString(),
        imageUrl: (j['imageUrl'] ?? j['image'] ?? '').toString(),
      );
}

/// Category ke andar ki chhoti category (left rail mein dikhti hai).
class SubCategory {
  final String id;
  final String name;
  final String categoryId;
  final String imageUrl;
  const SubCategory({
    required this.id,
    required this.name,
    required this.categoryId,
    this.imageUrl = '',
  });

  factory SubCategory.fromJson(Map<String, dynamic> j) => SubCategory(
        id: (j['id'] ?? j['_id'] ?? '').toString(),
        name: (j['name'] ?? 'Subcategory').toString(),
        categoryId: (j['categoryId'] ?? '').toString(),
        imageUrl: (j['imageUrl'] ?? j['image'] ?? '').toString(),
      );
}

class Supplier {
  final String id;
  final String name;
  final double rating;
  final int reviews;
  final double distanceKm;
  final bool openNow;
  final bool verified;
  final String area;
  final String about;
  final String imageUrl;
  final int deliveryMins;
  final List<String> categories;
  final String timing;
  final String phone;
  final double? latitude;
  final double? longitude;

  const Supplier({
    required this.id,
    required this.name,
    required this.rating,
    required this.reviews,
    required this.distanceKm,
    required this.openNow,
    required this.verified,
    required this.area,
    required this.about,
    this.imageUrl = '',
    this.deliveryMins = 30,
    this.categories = const <String>[],
    this.timing = 'Subah 8 baje - Raat 10 baje',
    this.phone = '',
    this.latitude,
    this.longitude,
  });

  String get distanceLabel => distanceKm < 1
      ? '${(distanceKm * 1000).round()} m'
      : '${distanceKm.toStringAsFixed(1)} km';

  Supplier copyWith({
    double? distanceKm,
    double? latitude,
    double? longitude,
    String? area,
    String? imageUrl,
  }) {
    return Supplier(
      id: id,
      name: name,
      rating: rating,
      reviews: reviews,
      distanceKm: distanceKm ?? this.distanceKm,
      openNow: openNow,
      verified: verified,
      area: area ?? this.area,
      about: about,
      imageUrl: imageUrl ?? this.imageUrl,
      deliveryMins: deliveryMins,
      categories: categories,
      timing: timing,
      phone: phone,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  factory Supplier.fromJson(Map<String, dynamic> j) => Supplier(
        id: (j['id'] ?? j['_id'] ?? '').toString(),
        name: (j['name'] ?? j['shopName'] ?? 'Supplier').toString(),
        rating: _toDouble(j['rating'], 4.5),
        reviews: _toInt(j['reviews'] ?? j['reviewCount'], 50),
        distanceKm: _toDouble(j['distanceKm'] ?? j['distance'], 1.5),
        openNow: j['openNow'] != false && j['isOpen'] != false,
        verified: j['verified'] != false,
        area: (j['area'] ?? j['address'] ?? 'Lal Bazar').toString(),
        about: (j['about'] ??
                j['description'] ??
                'Verified building material supplier.')
            .toString(),
        imageUrl: (j['imageUrl'] ?? j['image'] ?? '').toString(),
        deliveryMins: _toInt(j['deliveryMins'] ?? j['deliveryMinutes'], 30),
        categories: j['categories'] is List
            ? (j['categories'] as List)
                .map((dynamic e) => e.toString())
                .toList()
            : const <String>[],
        timing: (j['timing'] ?? j['openHours'] ?? 'Subah 8 baje - Raat 10 baje')
            .toString(),
        phone: (j['phone'] ?? '').toString(),
        latitude: j['latitude'] == null && j['lat'] == null
            ? null
            : _toDouble(j['latitude'] ?? j['lat']),
        longitude: j['longitude'] == null && j['lng'] == null
            ? null
            : _toDouble(j['longitude'] ?? j['lng']),
      );
}

/// Product ka pack-size / variant (jaise 25kg, 50kg ya 1L, 4L, 20L).
class ProductVariant {
  final String id;
  final String label;
  final double price;
  final double mrp;
  final String unit;
  const ProductVariant({
    required this.id,
    required this.label,
    required this.price,
    this.mrp = 0,
    this.unit = '',
  });

  int get discountPercent =>
      mrp > price && mrp > 0 ? (((mrp - price) / mrp) * 100).round() : 0;

  factory ProductVariant.fromJson(Map<String, dynamic> j) => ProductVariant(
        id: (j['id'] ?? j['_id'] ?? j['label'] ?? '').toString(),
        label: (j['label'] ?? j['name'] ?? 'Pack').toString(),
        price:
            _toDouble(j['effectivePrice'] ?? j['discountPrice'] ?? j['price']),
        mrp: _toDouble(j['mrp'] ?? j['compareAtPrice']),
        unit: (j['unit'] ?? '').toString(),
      );
}

class Product {
  final String id;
  final String name;
  final String categoryId;
  final String categoryName;
  final String supplierId;
  final String supplierName;
  final double price;
  final String unit;
  final bool inStock;
  final int stock;
  final String description;
  final double mrp;
  final int deliveryMins;
  final bool bestSeller;
  final bool trending;
  final String imageUrl;
  final String subcategoryId;
  final String subcategoryName;
  final String brand;
  final List<ProductVariant> variants;
  final double supplierDistanceKm;

  const Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.supplierId,
    required this.supplierName,
    required this.price,
    required this.unit,
    required this.inStock,
    required this.stock,
    required this.description,
    this.mrp = 0,
    this.deliveryMins = 30,
    this.bestSeller = false,
    this.trending = false,
    this.imageUrl = '',
    this.subcategoryId = '',
    this.subcategoryName = '',
    this.brand = '',
    this.variants = const <ProductVariant>[],
    this.supplierDistanceKm = 0,
  });

  bool get hasVariants => variants.length > 1;

  /// Card par dikhne wala default pack: jis variant ka price product
  /// price se match kare wahi, warna pehla variant. Card ka price aur
  /// cart mein jaane wala variant hamesha ek hi rahe, isliye ye zaroori hai.
  ProductVariant? get defaultVariant {
    if (variants.isEmpty) return null;
    for (final ProductVariant v in variants) {
      if (v.price == price) return v;
    }
    return variants.first;
  }

  String get displayBrand => brand.isNotEmpty ? brand : 'Splyzo';

  Product copyWith({
    String? imageUrl,
    String? subcategoryId,
    String? subcategoryName,
    String? brand,
    List<ProductVariant>? variants,
    double? supplierDistanceKm,
  }) {
    return Product(
      id: id,
      name: name,
      categoryId: categoryId,
      categoryName: categoryName,
      supplierId: supplierId,
      supplierName: supplierName,
      price: price,
      unit: unit,
      inStock: inStock,
      stock: stock,
      description: description,
      mrp: mrp,
      deliveryMins: deliveryMins,
      bestSeller: bestSeller,
      trending: trending,
      imageUrl: imageUrl ?? this.imageUrl,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      subcategoryName: subcategoryName ?? this.subcategoryName,
      brand: brand ?? this.brand,
      variants: variants ?? this.variants,
      supplierDistanceKm: supplierDistanceKm ?? this.supplierDistanceKm,
    );
  }

  int get discountPercent =>
      mrp > price && mrp > 0 ? (((mrp - price) / mrp) * 100).round() : 0;

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: (j['id'] ?? j['_id'] ?? '').toString(),
        name: (j['name'] ?? 'Product').toString(),
        categoryId: (j['categoryId'] ?? '').toString(),
        categoryName: (j['categoryName'] ?? j['category'] ?? '').toString(),
        supplierId: (j['supplierId'] ?? '').toString(),
        supplierName: (j['supplierName'] ?? '').toString(),
        price:
            _toDouble(j['effectivePrice'] ?? j['discountPrice'] ?? j['price']),
        unit: (j['unit'] ?? 'piece').toString(),
        inStock: j['inStock'] != false && _toInt(j['stock'], 1) > 0,
        stock: _toInt(j['stock'], 100),
        description:
            (j['description'] ?? 'Quality building material.').toString(),
        mrp: _toDouble(j['mrp'] ??
            j['compareAtPrice'] ??
            (j['discountPrice'] != null ? j['price'] : null)),
        deliveryMins: _toInt(j['deliveryMins'] ?? j['deliveryMinutes'], 30),
        bestSeller: j['bestSeller'] == true || j['isBestSeller'] == true,
        trending: j['trending'] == true || j['isTrending'] == true,
        imageUrl: (j['imageUrl'] ?? j['image'] ?? '').toString(),
        subcategoryId:
            (j['subcategoryId'] ?? j['subCategoryId'] ?? '').toString(),
        subcategoryName: (j['subcategoryName'] ??
                j['subCategoryName'] ??
                j['subcategory'] ??
                '')
            .toString(),
        brand: (j['brand'] ?? j['brandName'] ?? '').toString(),
        supplierDistanceKm:
            _toDouble(j['supplierDistanceKm'] ?? j['distanceKm']),
        variants: j['variants'] is List
            ? (j['variants'] as List)
                .whereType<Map>()
                .map((Map e) =>
                    ProductVariant.fromJson(Map<String, dynamic>.from(e)))
                .toList()
            : const <ProductVariant>[],
      );
}

class CartItem {
  final Product product;
  final int quantity;
  final ProductVariant? variant;
  const CartItem({required this.product, required this.quantity, this.variant});
  double get unitPrice => variant?.price ?? product.price;
  String get unitLabel => (variant != null && variant!.unit.isNotEmpty)
      ? variant!.unit
      : product.unit;
  String get variantLabel => variant?.label ?? '';
  double get total => unitPrice * quantity;
  double get unitMrp {
    final double m = variant?.mrp ?? product.mrp;
    return m > unitPrice ? m : unitPrice;
  }

  double get mrpTotal => unitMrp * quantity;
  double get savings => mrpTotal - total;
}

class OrderModel {
  final String id;
  final String title;
  final double total;
  final String
      status; // PLACED, CONFIRMED, PACKED, OUT_FOR_DELIVERY, DELIVERED, CANCELLED
  final String address;
  final String dateLabel;
  final int itemTypes;
  final List<CartItem> items;

  const OrderModel({
    required this.id,
    required this.title,
    required this.total,
    required this.status,
    required this.address,
    required this.dateLabel,
    required this.itemTypes,
    this.items = const <CartItem>[],
  });

  String get statusLabel {
    switch (status) {
      case 'PLACED':
        return 'Processing';
      case 'CONFIRMED':
        return 'Confirmed';
      case 'PACKED':
        return 'Packed';
      case 'OUT_FOR_DELIVERY':
        return 'Out for delivery';
      case 'DELIVERED':
        return 'Delivered';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return status;
    }
  }

  bool get isActive => status != 'DELIVERED' && status != 'CANCELLED';

  factory OrderModel.fromJson(Map<String, dynamic> j) {
    final dynamic items = j['items'];
    return OrderModel(
      id: (j['id'] ?? j['_id'] ?? j['orderRef'] ?? '').toString(),
      title: (j['title'] ?? 'Building materials').toString(),
      total: _toDouble(j['total'] ?? j['subtotal'] ?? j['amount']),
      status: (j['status'] ?? 'PLACED').toString().toUpperCase(),
      address: (j['address'] ?? 'Lal Bazar').toString(),
      dateLabel: (j['dateLabel'] ?? j['createdAt'] ?? '').toString(),
      itemTypes: items is List ? items.length : _toInt(j['itemTypes'], 1),
    );
  }
}

class ExpertService {
  final String id;
  final String name;
  final String hindiName;
  final double visitCharge;
  final double dayRate;
  final double rating;
  final String description;
  const ExpertService({
    required this.id,
    required this.name,
    required this.hindiName,
    required this.visitCharge,
    required this.dayRate,
    required this.rating,
    required this.description,
  });

  ExpertService copyWith({double? visitCharge}) => ExpertService(
        id: id,
        name: name,
        hindiName: hindiName,
        visitCharge: visitCharge ?? this.visitCharge,
        dayRate: dayRate,
        rating: rating,
        description: description,
      );
}

/// Status ko screen par dikhane wala naam: PENDING -> Pending.
String statusLabelOf(String status) {
  final String s = status.trim().toUpperCase();
  switch (s) {
    case 'PENDING':
      return 'Pending';
    case 'CONFIRMED':
      return 'Confirmed';
    case 'COMPLETED':
      return 'Completed';
    case 'CANCELLED':
    case 'CANCELED':
      return 'Cancelled';
    case 'RESPONDED':
      return 'Price aa gaya';
    case 'ACCEPTED':
      return 'Accepted';
    case 'REJECTED':
      return 'Rejected';
    default:
      if (s.isEmpty) return 'Pending';
      return s[0] + s.substring(1).toLowerCase().replaceAll('_', ' ');
  }
}

class ServiceBooking {
  final String id;
  final ExpertService service;
  final String dateLabel;
  final String timeSlot;
  final String address;
  final String note;

  /// Backend status: PENDING / CONFIRMED / COMPLETED / CANCELLED.
  /// Demo (local) booking ka status CONFIRMED rehta hai.
  final String status;
  const ServiceBooking({
    required this.id,
    required this.service,
    required this.dateLabel,
    required this.timeSlot,
    required this.address,
    required this.note,
    this.status = 'CONFIRMED',
  });

  String get statusLabel => statusLabelOf(status);

  /// Backend booking (GET /services/bookings): id, serviceId,
  /// serviceName, charge, address, preferredDate, preferredTime,
  /// note, status. [service] demo list se mila hua expert ho to
  /// wahi use hota hai, warna serviceName/charge se ban jata hai.
  factory ServiceBooking.fromJson(Map<String, dynamic> j,
      {ExpertService? service}) {
    final String serviceId = (j['serviceId'] ?? '').toString();
    final String serviceName =
        (j['serviceName'] ?? service?.name ?? 'Expert').toString();
    final double charge = _toDouble(j['charge'] ?? j['visitCharge']);
    final ExpertService svc = service != null
        ? service.copyWith(visitCharge: charge > 0 ? charge : null)
        : ExpertService(
            id: serviceId,
            name: serviceName,
            hindiName: '',
            visitCharge: charge,
            dayRate: 0,
            rating: 0,
            description: '',
          );
    return ServiceBooking(
      id: (j['id'] ?? j['_id'] ?? '').toString(),
      service: svc,
      dateLabel:
          (j['preferredDate'] ?? j['date'] ?? j['dateLabel'] ?? '').toString(),
      timeSlot: (j['preferredTime'] ?? j['timeSlot'] ?? '').toString(),
      address: (j['address'] ?? '').toString(),
      note: (j['note'] ?? '').toString(),
      status: (j['status'] ?? 'PENDING').toString().toUpperCase(),
    );
  }

  ServiceBooking copyWith({String? status}) => ServiceBooking(
        id: id,
        service: service,
        dateLabel: dateLabel,
        timeSlot: timeSlot,
        address: address,
        note: note,
        status: status ?? this.status,
      );
}

/// Bulk quote request. Backend: GET /quotes -> id, material,
/// quantity, unit, note, deliveryAddress, status
/// (PENDING / RESPONDED / ACCEPTED / REJECTED), supplierPrice,
/// supplierMessage. Price reply aaye to supplierPrice bhara hota hai.
class QuoteRequest {
  final String id;
  final String material;
  final double quantity;
  final String unit;
  final String note;
  final String deliveryAddress;
  final String status;
  final double? supplierPrice;
  final String supplierMessage;
  const QuoteRequest({
    required this.id,
    required this.material,
    required this.quantity,
    this.unit = '',
    this.note = '',
    this.deliveryAddress = '',
    this.status = 'PENDING',
    this.supplierPrice,
    this.supplierMessage = '',
  });

  String get statusLabel => statusLabelOf(status);

  String get quantityLabel {
    final String q = quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toString();
    return unit.isEmpty ? q : '$q $unit';
  }

  factory QuoteRequest.fromJson(Map<String, dynamic> j) {
    final dynamic price = j['supplierPrice'] ?? j['quotedPrice'] ?? j['price'];
    return QuoteRequest(
      id: (j['id'] ?? j['_id'] ?? '').toString(),
      material: (j['material'] ?? j['category'] ?? 'Material').toString(),
      quantity: _toDouble(j['quantity']),
      unit: (j['unit'] ?? '').toString(),
      note: (j['note'] ?? j['notes'] ?? '').toString(),
      deliveryAddress:
          (j['deliveryAddress'] ?? j['deliverySite'] ?? '').toString(),
      status: (j['status'] ?? 'PENDING').toString().toUpperCase(),
      supplierPrice: price == null ? null : _toDouble(price),
      supplierMessage: (j['supplierMessage'] ?? j['message'] ?? '').toString(),
    );
  }

  QuoteRequest copyWith({String? status, double? supplierPrice}) =>
      QuoteRequest(
        id: id,
        material: material,
        quantity: quantity,
        unit: unit,
        note: note,
        deliveryAddress: deliveryAddress,
        status: status ?? this.status,
        supplierPrice: supplierPrice ?? this.supplierPrice,
        supplierMessage: supplierMessage,
      );
}

/// Indian number format: ₹1,75,610 (lakh/crore style commas).
String money(double v) {
  final bool whole = v == v.roundToDouble();
  final String sign = v < 0 ? '-' : '';
  final double abs = v.abs();
  String intPart = abs.floor().toString();
  if (intPart.length > 3) {
    final String last3 = intPart.substring(intPart.length - 3);
    String rest = intPart.substring(0, intPart.length - 3);
    final List<String> parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    intPart = '${parts.join(',')},$last3';
  }
  if (whole) return '$sign₹$intPart';
  final String paise =
      ((abs - abs.floor()) * 100).round().toString().padLeft(2, '0');
  return '$sign₹$intPart.$paise';
}
