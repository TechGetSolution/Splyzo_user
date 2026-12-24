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
  });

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
  });

  Product copyWith(
      {String? imageUrl, String? subcategoryId, String? subcategoryName}) {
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
      );
}

class CartItem {
  final Product product;
  final int quantity;
  const CartItem({required this.product, required this.quantity});
  double get total => product.price * quantity;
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
}

class ServiceBooking {
  final String id;
  final ExpertService service;
  final String dateLabel;
  final String timeSlot;
  final String address;
  final String note;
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
}

String money(double v) {
  final bool whole = v == v.roundToDouble();
  return '₹${v.toStringAsFixed(whole ? 0 : 2)}';
}
