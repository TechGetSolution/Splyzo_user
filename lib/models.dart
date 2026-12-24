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
  const Category({required this.id, required this.name});

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        id: (j['id'] ?? j['_id'] ?? '').toString(),
        name: (j['name'] ?? 'Category').toString(),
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
        about: (j['about'] ?? j['description'] ??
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
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: (j['id'] ?? j['_id'] ?? '').toString(),
        name: (j['name'] ?? 'Product').toString(),
        categoryId: (j['categoryId'] ?? '').toString(),
        categoryName: (j['categoryName'] ?? j['category'] ?? '').toString(),
        supplierId: (j['supplierId'] ?? '').toString(),
        supplierName: (j['supplierName'] ?? '').toString(),
        price: _toDouble(j['price']),
        unit: (j['unit'] ?? 'piece').toString(),
        inStock: j['inStock'] != false && _toInt(j['stock'], 1) > 0,
        stock: _toInt(j['stock'], 100),
        description:
            (j['description'] ?? 'Quality building material.').toString(),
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
  final String status; // PLACED, CONFIRMED, PACKED, OUT_FOR_DELIVERY, DELIVERED, CANCELLED
  final String address;
  final String dateLabel;
  final int itemTypes;

  const OrderModel({
    required this.id,
    required this.title,
    required this.total,
    required this.status,
    required this.address,
    required this.dateLabel,
    required this.itemTypes,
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

String money(double v) {
  final bool whole = v == v.roundToDouble();
  return '₹${v.toStringAsFixed(whole ? 0 : 2)}';
}
