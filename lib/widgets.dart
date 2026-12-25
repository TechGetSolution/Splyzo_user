import 'package:flutter/material.dart';

import 'models.dart';
import 'theme.dart';

/// Responsive wrapper: phone par full width, tablet/desktop par
/// max content width ke saath center mein.
class ResponsiveBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const ResponsiveBody({super.key, required this.child, this.maxWidth = 1100});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double pad = constraints.maxWidth >= 900
            ? 32
            : constraints.maxWidth >= 600
                ? 24
                : 16;
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Width ke hisaab se grid columns (phone / large phone / tablet).
int gridColumns(double width, {int phone = 4, int tablet = 6}) {
  if (width >= 1000) return tablet + 2;
  if (width >= 700) return tablet;
  if (width >= 480) return phone + 1;
  return phone;
}


/// Text scale factor (user ne font bada kiya ho to 1.3 tak).
double appTextScale(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1).clamp(0.85, 1.4);

/// Product card ki photo height card width ke hisaab se:
/// chhota phone = chhoti photo, taaki price ke liye jagah bache.
double productCardImageHeight(double cardWidth) =>
    ((cardWidth - 16) * 0.66).clamp(76.0, 118.0);

/// Product card ki kul height: photo + saara text + price.
/// Grid ko yahi height di jati hai (mainAxisExtent), isliye
/// kisi bhi phone par price neeche kat-ti nahi.
double productCardExtent(double cardWidth, double scale,
    {bool showSupplier = true}) {
  final double s = scale.clamp(0.85, 1.4);
  return 16 + // card padding upar+neeche
      productCardImageHeight(cardWidth) +
      17 + // ADD button overlap ki jagah
      15 * s + // brand
      2 +
      36 * s + // naam (2 line reserve)
      (showSupplier ? 3 + 16 * s : 0) + // supplier + distance (1 line)
      15 * s + // per unit / pack line
      4 +
      23 * s + // price
      6; // safety buffer
}

/// Product grid delegate: fixed aspect ratio ki jagah content
/// ke hisaab se height, har screen width par sahi.
SliverGridDelegate productGridDelegate({
  required BuildContext context,
  required double width,
  required int cols,
  double spacing = 12,
  bool showSupplier = true,
}) {
  final double cardWidth = (width - spacing * (cols - 1)) / cols;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: cols,
    crossAxisSpacing: spacing,
    mainAxisSpacing: spacing,
    mainAxisExtent:
        productCardExtent(cardWidth, appTextScale(context), showSupplier: showSupplier),
  );
}

/// Category tile ki kul height: photo + naam (2 line reserve).
double categoryTileExtent(double tileWidth, double scale) {
  final double s = scale.clamp(0.85, 1.4);
  return (tileWidth * 0.92).clamp(56.0, 120.0) + 8 + 36 * s + 4;
}

SliverGridDelegate categoryGridDelegate({
  required BuildContext context,
  required double width,
  required int cols,
  double spacing = 12,
  double mainSpacing = 14,
}) {
  final double tileWidth = (width - spacing * (cols - 1)) / cols;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: cols,
    crossAxisSpacing: spacing,
    mainAxisSpacing: mainSpacing,
    mainAxisExtent: categoryTileExtent(tileWidth, appTextScale(context)),
  );
}

/// Supplier card ki kul height (home horizontal + nearby grid dono).
double supplierCardExtent(double cardWidth, double scale) {
  final double s = scale.clamp(0.85, 1.4);
  final double img = (cardWidth * 0.40).clamp(82.0, 112.0);
  return img + 24 + 20 * s + 4 + 17 * s + 8 + 16 * s + 4;
}

SliverGridDelegate supplierGridDelegate({
  required BuildContext context,
  required double width,
  required int cols,
  double spacing = 16,
}) {
  final double cardWidth = (width - spacing * (cols - 1)) / cols;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: cols,
    crossAxisSpacing: spacing,
    mainAxisSpacing: 18,
    mainAxisExtent: supplierCardExtent(cardWidth, appTextScale(context)),
  );
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  const SectionTitle({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: AppColors.orange,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
          ),
          if (actionLabel != null)
            Flexible(
              child: TextButton(
                onPressed: onAction,
                child: Text(
                  actionLabel!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.orange,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            )
          : Text(label),
    );
  }
}

IconData categoryIcon(String name) {
  final String n = name.toLowerCase();
  if (n.contains('cement')) return Icons.inventory_2_outlined;
  if (n.contains('brick')) return Icons.view_module_outlined;
  if (n.contains('steel')) return Icons.horizontal_rule;
  if (n.contains('sand')) return Icons.landscape_outlined;
  if (n.contains('paint')) return Icons.format_paint_outlined;
  if (n.contains('electric')) return Icons.electrical_services_outlined;
  if (n.contains('plumb')) return Icons.plumbing_outlined;
  if (n.contains('plywood') || n.contains('laminate'))
    return Icons.layers_outlined;
  if (n.contains('ceiling') || n.contains('drywall'))
    return Icons.roofing_outlined;
  if (n.contains('adhesive') || n.contains('sealant'))
    return Icons.opacity_outlined;
  if (n.contains('light')) return Icons.lightbulb_outline;
  if (n.contains('hardware') || n.contains('fitting'))
    return Icons.handyman_outlined;
  if (n.contains('sanitary') || n.contains('bath'))
    return Icons.bathtub_outlined;
  if (n.contains('water')) return Icons.water_drop_outlined;
  if (n.contains('tool')) return Icons.construction_outlined;
  if (n.contains('chemical')) return Icons.science_outlined;
  if (n.contains('appliance')) return Icons.kitchen_outlined;
  if (n.contains('tile')) return Icons.grid_view_outlined;
  return Icons.category_outlined;
}

Color categoryColor(String name) {
  final String n = name.toLowerCase();
  if (n.contains('cement')) return const Color(0xFFFFF3D6);
  if (n.contains('brick')) return const Color(0xFFFFE8E0);
  if (n.contains('steel')) return const Color(0xFFE3ECF7);
  if (n.contains('sand')) return const Color(0xFFFFEFD9);
  if (n.contains('paint')) return const Color(0xFFE8F4FF);
  if (n.contains('electric')) return const Color(0xFFFFF0E0);
  if (n.contains('plumb')) return const Color(0xFFE6F0FA);
  if (n.contains('tile')) return const Color(0xFFFDECEC);
  return AppColors.lightBlue;
}

/// Real photo with sundar fallback: image load fail ho to icon + rang.
class MaterialImage extends StatelessWidget {
  final String imageUrl;
  final String fallbackName;
  final double? height;
  final double? width;
  final double radius;
  const MaterialImage({
    super.key,
    required this.imageUrl,
    required this.fallbackName,
    this.height,
    this.width,
    this.radius = 14,
  });

  Widget _fallback() {
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[categoryColor(fallbackName), AppColors.lightBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(categoryIcon(fallbackName), size: 40, color: AppColors.navy),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) return _fallback();
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        imageUrl,
        height: height,
        width: width ?? double.infinity,
        fit: BoxFit.cover,
        loadingBuilder:
            (BuildContext context, Widget child, ImageChunkEvent? progress) {
          if (progress == null) return child;
          return ShimmerBox(height: height ?? 90, width: width, radius: radius);
        },
        errorBuilder: (BuildContext context, Object error, StackTrace? st) =>
            _fallback(),
      ),
    );
  }
}

/// Demo store hours: subah 8 baje se raat 10 baje tak open.
bool isStoreOpen([DateTime? now]) {
  final int hour = (now ?? DateTime.now()).hour;
  return hour >= 8 && hour < 22;
}

String storeClosedMessage([DateTime? now]) {
  final int hour = (now ?? DateTime.now()).hour;
  if (hour < 8) return "Store is closed. We'll open at 8:00 AM.";
  return "Store is closed. We'll open tomorrow at 8:00 AM.";
}

/// Band hone par pill/badge par dikhne wala label (ek hi sach har jagah).
String storeOpensLabel([DateTime? now]) {
  final int hour = (now ?? DateTime.now()).hour;
  return hour < 8 ? 'Opens 8 AM' : 'Opens tomorrow 8 AM';
}

/// Supplier sach mein open hai ya nahi: store timing AND supplier ka
/// apna openNow. Home pill, supplier card, detail, filter — sab yahi use
/// karte hain, taaki "Not Available" ke saath "Open Now" na dikhe.
bool supplierOpenNow(Supplier supplier, [DateTime? now]) =>
    isStoreOpen(now) && supplier.openNow;

String supplierStatusLabel(Supplier supplier, [DateTime? now]) {
  if (supplierOpenNow(supplier, now)) return 'Open Now';
  if (!isStoreOpen(now)) return storeOpensLabel(now);
  return 'Closed';
}

/// Halki chamakti hui loading placeholder (shimmer).
class ShimmerBox extends StatefulWidget {
  final double height;
  final double? width;
  final double radius;
  const ShimmerBox({super.key, this.height = 16, this.width, this.radius = 10});
  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (BuildContext context, Widget? _) {
        return Container(
          height: widget.height,
          width: widget.width ?? double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              colors: <Color>[
                AppColors.lightBlue,
                Color.lerp(AppColors.lightBlue, Colors.white, _c.value)!,
                AppColors.lightBlue,
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Product grid jaisa shimmer loading.
class ProductGridShimmer extends StatelessWidget {
  const ProductGridShimmer({super.key});
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: productGridDelegate(
          context: context,
          width: MediaQuery.sizeOf(context).width - 32,
          cols: 2),
      itemCount: 6,
      itemBuilder: (BuildContext context, int i) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border)),
        child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ShimmerBox(height: 104, radius: 14),
              SizedBox(height: 12),
              ShimmerBox(height: 14, width: 90),
              SizedBox(height: 8),
              ShimmerBox(height: 14),
              SizedBox(height: 8),
              ShimmerBox(height: 18, width: 70),
            ]),
      ),
    );
  }
}

/// Variant chunne ki bottom sheet. Chuna hua variant return karti hai.
Future<ProductVariant?> showVariantSheet(BuildContext context, Product product,
    {int Function(ProductVariant)? quantityForVariant}) {
  return showModalBottomSheet<ProductVariant>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (BuildContext sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(3)),
                ),
              ),
              const SizedBox(height: 16),
              Row(children: <Widget>[
                SizedBox(
                    width: 56,
                    child: MaterialImage(
                        imageUrl: product.imageUrl,
                        fallbackName: product.categoryName,
                        height: 56,
                        radius: 12)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(product.displayBrand,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textGrey)),
                        Text(product.name,
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textDark)),
                        const Text('Pack size choose karo',
                            style: TextStyle(
                                fontSize: 12.5, color: AppColors.textGrey)),
                      ]),
                ),
              ]),
              const SizedBox(height: 16),
              ...product.variants.map((ProductVariant v) {
                return InkWell(
                  onTap: () => Navigator.of(sheetContext).pop(v),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border)),
                    child: Row(children: <Widget>[
                      const Icon(Icons.inventory_2_outlined,
                          color: AppColors.orange),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Row(children: <Widget>[
                        Flexible(
                          child: Text(v.label,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark)),
                        ),
                        if ((quantityForVariant?.call(v) ?? 0) > 0) ...<Widget>[
                          const SizedBox(width: 8),
                          SmallBadge(
                              label: 'Cart: ${quantityForVariant!.call(v)}',
                              bg: AppColors.navy,
                              fg: Colors.white),
                        ],
                      ])),
                      if (v.discountPercent > 0) ...<Widget>[
                        Text('${v.discountPercent}% off',
                            style: const TextStyle(
                                color: AppColors.green,
                                fontWeight: FontWeight.w800,
                                fontSize: 12)),
                        const SizedBox(width: 8),
                      ],
                      if (v.mrp > v.price) ...<Widget>[
                        Text(money(v.mrp),
                            style: const TextStyle(
                                color: AppColors.textGrey,
                                fontSize: 12,
                                decoration: TextDecoration.lineThrough)),
                        const SizedBox(width: 6),
                      ],
                      Text(money(v.price),
                          style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: AppColors.navy,
                              fontSize: 16)),
                    ]),
                  ),
                );
              }),
            ],
          ),
        ),
      );
    },
  );
}

/// Advance ADD button: photo par overlap ke liye compact white/orange style.
/// Variants hon to neeche "2 options" subtext; tap par variant sheet khulti hai.
/// Add hone ke baad "<< - qty + >>" bulk stepper pill ban jata hai
/// (<< >> se 10-10, - + se 1-1 quantity badhti/ghatti hai).
class AddToCartButton extends StatelessWidget {
  final Product product;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;
  final ValueChanged<ProductVariant>? onVariantSelected;
  final int Function(ProductVariant)? quantityForVariant;
  final bool compact;
  const AddToCartButton({
    super.key,
    required this.product,
    required this.quantity,
    required this.onQuantityChanged,
    this.onVariantSelected,
    this.quantityForVariant,
    this.compact = false,
  });

  Future<void> _add(BuildContext context) async {
    if (product.hasVariants) {
      final ProductVariant? v = await showVariantSheet(context, product,
          quantityForVariant: quantityForVariant);
      if (v == null) return;
      if (onVariantSelected != null) {
        onVariantSelected!(v);
      } else {
        onQuantityChanged(1);
      }
    } else {
      onQuantityChanged(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double h = (compact ? 36 : 46) * appTextScale(context).clamp(1.0, 1.3);
    Widget child;
    if (!product.inStock) {
      child = Container(
        key: const ValueKey<String>('oos'),
        height: h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: AppColors.lightBlue,
            borderRadius: BorderRadius.circular(12)),
        child: const Text('OUT OF STOCK',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: AppColors.textGrey)),
      );
    } else if (quantity <= 0) {
      child = Material(
        key: const ValueKey<String>('add'),
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        elevation: compact ? 3 : 0,
        shadowColor: Colors.black26,
        child: InkWell(
          onTap: () => _add(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.orange, width: 1.6),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text('ADD',
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.orange,
                        height: 1.05)),
                if (product.hasVariants)
                  Text('${product.variants.length} options',
                      style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textGrey,
                          height: 1.05)),
              ],
              ),
            ),
          ),
        ),
      );
    } else {
      child = Container(
        key: const ValueKey<String>('stepper'),
        height: h,
        decoration: BoxDecoration(
          color: AppColors.navy,
          borderRadius: BorderRadius.circular(12),
          boxShadow: compact
              ? const <BoxShadow>[
                  BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(0, 3))
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            _stepBtn(Icons.keyboard_double_arrow_left, '10 kam karo',
                () => onQuantityChanged(quantity - 10 < 0 ? 0 : quantity - 10)),
            _stepBtn(Icons.remove, 'Kam karo',
                () => onQuantityChanged(quantity - 1)),
            Flexible(
              child: Text('$quantity',
                  maxLines: 1,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900)),
            ),
            _stepBtn(Icons.add, 'Aur add karo',
                () => onQuantityChanged(quantity + 1)),
            _stepBtn(Icons.keyboard_double_arrow_right, '10 aur add karo',
                () => _bulkAdd(context)),
          ],
        ),
      );
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (Widget c, Animation<double> a) => ScaleTransition(
          scale: Tween<double>(begin: 0.85, end: 1).animate(a),
          child: FadeTransition(opacity: a, child: c)),
      child: SizedBox(width: double.infinity, child: child),
    );
  }

  /// >> se +10: badi quantity ho jaye to Undo wala snackbar, taaki
  /// galti se 31 commode jaisi quantity na jud jaye.
  void _bulkAdd(BuildContext context) {
    final int old = quantity;
    final int next = old + 10;
    onQuantityChanged(next);
    if (next >= 20) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product.name}: quantity $next ho gayi hai'),
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => onQuantityChanged(old),
          ),
        ),
      );
    }
  }

  Widget _stepBtn(IconData icon, String tip, VoidCallback onTap) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white, size: 18),
      tooltip: tip,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 25, minHeight: 38),
      style: IconButton.styleFrom(
          minimumSize: const Size(25, 38),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      visualDensity: VisualDensity.compact,
    );
  }
}

/// Floating View Cart pill: cart items ki chhoti photo thumbnails
/// (3 tak overlap), "View Cart" + "X Items", slide-in animation ke saath.
/// Cart khaali ho to gayab.
class FloatingCartBar extends StatelessWidget {
  final int itemCount;
  final int productTypes;
  final double total;
  final VoidCallback onTap;
  final List<CartItem> items;
  const FloatingCartBar({
    super.key,
    required this.itemCount,
    this.productTypes = 0,
    required this.total,
    required this.onTap,
    this.items = const <CartItem>[],
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (Widget c, Animation<double> a) => SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 1.4), end: Offset.zero)
            .animate(a),
        child: FadeTransition(opacity: a, child: c),
      ),
      child: itemCount <= 0
          ? const SizedBox.shrink(key: ValueKey<String>('empty'))
          : SafeArea(
              key: const ValueKey<String>('pill'),
              child: Align(
                alignment: Alignment.center,
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 6, 28, 12),
                  child: Material(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(999),
                    elevation: 8,
                    shadowColor: Colors.black38,
                    child: InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 9),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.sizeOf(context).width - 84),
                          child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (items.isNotEmpty) ...<Widget>[
                              SizedBox(
                                width: 34 + (items.take(3).length - 1) * 22,
                                height: 38,
                                child: Stack(
                                  children: <Widget>[
                                    for (int i = 0;
                                        i < items.take(3).length;
                                        i++)
                                      Positioned(
                                        left: i * 22.0,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: Colors.white, width: 2),
                                          ),
                                          child: ClipOval(
                                            child: MaterialImage(
                                              imageUrl:
                                                  items[i].product.imageUrl,
                                              fallbackName:
                                                  items[i].product.categoryName,
                                              height: 34,
                                              width: 34,
                                              radius: 17,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                            ] else ...<Widget>[
                              const Icon(Icons.shopping_cart,
                                  color: Colors.white, size: 22),
                              const SizedBox(width: 10),
                            ],
                            Flexible(
                              child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const Text('View Cart',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        height: 1.1)),
                                Text(
                                    productTypes > 0
                                        ? '$productTypes ${productTypes == 1 ? 'product' : 'products'} • $itemCount units • ${money(total)}'
                                        : '$itemCount units • ${money(total)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        height: 1.1)),
                              ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(Icons.arrow_forward,
                                color: AppColors.orange, size: 19),
                          ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class CategoryTile extends StatelessWidget {
  final Category category;
  final VoidCallback onTap;
  const CategoryTile({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Saaf style: koi card box/border nahi, safed background par badi
    // photo aur neeche center mein naam. Naam ki height fix hai taaki
    // ek line aur do line wale naam ek saar dikhen (Water Proofing
    // jaisa naam kabhi kata nahi dikhega).
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: MaterialImage(
              imageUrl: category.imageUrl,
              fallbackName: category.name,
              radius: 16,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 36 * appTextScale(context),
            child: Text(
              category.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.25,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Nearby supplier card: real shop photo, naam, distance, rating,
/// Open/Closed aur delivery time. Home horizontal scroll aur
/// Nearby Suppliers list dono mein use hota hai.
class SupplierCard extends StatelessWidget {
  final Supplier supplier;
  final VoidCallback onTap;
  const SupplierCard({super.key, required this.supplier, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Supplier s = supplier;
    final double scale = appTextScale(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Stack(
              children: <Widget>[
                Opacity(
                  opacity: supplierOpenNow(s) ? 1 : 0.55,
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints c) =>
                        MaterialImage(
                      imageUrl: s.imageUrl,
                      fallbackName: s.categories.isNotEmpty
                          ? s.categories.first
                          : 'Cement',
                      height: (c.maxWidth * 0.40).clamp(82.0, 112.0),
                      radius: 0,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: SmallBadge(
                      label: supplierStatusLabel(s),
                      bg: supplierOpenNow(s) ? AppColors.green : Colors.red,
                      fg: Colors.white),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: SmallBadge(
                      label: '${s.deliveryMins} min',
                      bg: Colors.white,
                      fg: AppColors.green,
                      icon: Icons.bolt),
                ),
                if (s.verified)
                  const Positioned(
                    top: 8,
                    right: 8,
                    child: SmallBadge(
                        label: 'Verified',
                        bg: AppColors.navy,
                        fg: Colors.white,
                        icon: Icons.verified),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    height: 20 * scale,
                    child: Text(
                    s.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: AppColors.textDark,
                    ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 17 * scale,
                    child: Row(
                    children: <Widget>[
                      const Icon(Icons.star, size: 15, color: AppColors.orange),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text('${s.rating} (${s.reviews})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textGrey)),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.location_on,
                          size: 14, color: AppColors.orange),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text('${s.distanceLabel} • ${s.area}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark)),
                      ),
                    ],
                    ),
                  ),
                  if (s.categories.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 16 * scale,
                      child: Text(s.categories.take(3).join(' • '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 11.5, color: AppColors.textGrey)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductVisual extends StatelessWidget {
  final Product product;
  final double height;
  const ProductVisual({super.key, required this.product, this.height = 90});

  @override
  Widget build(BuildContext context) {
    return MaterialImage(
      imageUrl: product.imageUrl,
      fallbackName: product.categoryName,
      height: height,
    );
  }
}

class SmallBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final IconData? icon;
  const SmallBadge(
      {super.key,
      required this.label,
      required this.bg,
      required this.fg,
      this.icon});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        if (icon != null) ...<Widget>[
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 2)
        ],
        Flexible(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w800, color: fg)),
        ),
      ]),
    );
  }
}

Widget productBadges(Product product) {
  return Wrap(spacing: 4, runSpacing: 4, children: <Widget>[
    SmallBadge(
        label: '${product.deliveryMins} min',
        bg: const Color(0xFFE2F5E9),
        fg: AppColors.green,
        icon: Icons.bolt),
    if (product.discountPercent > 0)
      SmallBadge(
          label: '${product.discountPercent}% OFF',
          bg: const Color(0xFFFFEFE0),
          fg: AppColors.orange),
    if (!product.inStock)
      const SmallBadge(
          label: 'Out of Stock', bg: Color(0xFFFBE7E7), fg: Colors.red),
  ]);
}

/// Advance product card: white card, badi real photo, ADD button photo ke
/// bottom-right par overlap, brand chhota grey, naam bold, price bold.
class ProductCard extends StatelessWidget {
  final Product product;
  final int quantity;
  final VoidCallback onTap;
  final ValueChanged<int> onQuantityChanged;
  final ValueChanged<ProductVariant>? onVariantSelected;

  /// Card par dikhne wala pack (chuna hua variant). Price, unit aur
  /// quantity isi pack ke hote hain taaki cart total se hamesha match kare.
  final ProductVariant? selectedVariant;
  final int Function(ProductVariant)? quantityForVariant;

  /// Dusre packs mein cart mein kitna hai (chhota note).
  final int otherVariantQuantity;

  /// Category-detail grid mein PDF jaisa saaf card: supplier line nahi.
  final bool showSupplier;
  const ProductCard({
    super.key,
    required this.product,
    required this.quantity,
    required this.onTap,
    required this.onQuantityChanged,
    this.onVariantSelected,
    this.selectedVariant,
    this.quantityForVariant,
    this.otherVariantQuantity = 0,
    this.showSupplier = true,
  });

  @override
  Widget build(BuildContext context) {
    final ProductVariant? variant = selectedVariant ?? product.defaultVariant;
    final double displayPrice = variant?.price ?? product.price;
    final double displayMrp = variant?.mrp ?? product.mrp;
    final int displayDiscount =
        variant?.discountPercent ?? product.discountPercent;
    final String displayUnit = (variant != null && variant.unit.isNotEmpty)
        ? variant.unit
        : product.unit;
    final double scale = appTextScale(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF0F3F8)),
        ),
        clipBehavior: Clip.antiAlias,
        padding: const EdgeInsets.all(8),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            // Photo height card width ke hisaab se: chhote phone par
            // chhoti photo, taaki naam/supplier/price kabhi na kate.
            final double imgH = productCardImageHeight(c.maxWidth + 16);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Opacity(
                      opacity: product.inStock ? 1 : 0.45,
                      child: ProductVisual(product: product, height: imgH),
                    ),
                    if (displayDiscount > 0)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: SmallBadge(
                            label: '$displayDiscount% OFF',
                            bg: AppColors.green,
                            fg: Colors.white),
                      ),
                    if (!product.inStock)
                      const Positioned(
                        bottom: 26,
                        left: 6,
                        child: SmallBadge(
                            label: 'Out of Stock',
                            bg: Colors.red,
                            fg: Colors.white),
                      ),
                    // ADD / stepper photo ke bottom-right par overlap.
                    // Chhote card par stepper width bhi chhoti, card se
                    // bahar kabhi nahi jayegi.
                    Positioned(
                      right: 2,
                      bottom: -13,
                      width: quantity > 0
                          ? (c.maxWidth < 150 ? c.maxWidth - 4 : 126)
                          : 72,
                      child: AddToCartButton(
                        product: product,
                        quantity: quantity,
                        onQuantityChanged: onQuantityChanged,
                        onVariantSelected: onVariantSelected,
                        quantityForVariant: quantityForVariant,
                        compact: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                SizedBox(
                  height: 15 * scale,
                  child: Text(
                    product.displayBrand,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textGrey),
                  ),
                ),
                const SizedBox(height: 2),
                // Naam ke liye 2 line ki jagah hamesha reserve:
                // chhota naam ho ya bada, card ki height ek jaisi.
                SizedBox(
                  height: 36 * scale,
                  child: Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                      height: 1.2,
                    ),
                  ),
                ),
                if (showSupplier) ...<Widget>[
                  const SizedBox(height: 3),
                  SizedBox(
                    height: 16 * scale,
                    child: Row(children: <Widget>[
                      const Icon(Icons.storefront_outlined,
                          size: 13, color: AppColors.orange),
                      const SizedBox(width: 3),
                      // Supplier naam ek hi line mein, distance alag
                      // hamesha dikhta hai (naam lamba ho to naam kate,
                      // distance nahi).
                      Expanded(
                        flex: 2,
                        child: Text(
                          product.supplierName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textGrey),
                        ),
                      ),
                      if (product.supplierDistanceKm > 0)
                        Flexible(
                          child: Text(
                          '• ${product.supplierDistanceKm.toStringAsFixed(product.supplierDistanceKm % 1 == 0 ? 0 : 1)} km',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy),
                          ),
                        ),
                    ]),
                  ),
                ],
                SizedBox(
                  height: 15 * scale,
                  child: Text(
                    variant == null
                        ? 'per $displayUnit'
                        : '${variant.label} • per $displayUnit'
                            '${otherVariantQuantity > 0 ? ' • dusra pack cart mein: $otherVariantQuantity' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: variant == null
                            ? FontWeight.normal
                            : FontWeight.w700,
                        color:
                            variant == null ? AppColors.textGrey : AppColors.navy),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 23 * scale,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(money(displayPrice),
                            style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: AppColors.navy)),
                        if (displayMrp > displayPrice) ...<Widget>[
                          const SizedBox(width: 6),
                          Text(money(displayMrp),
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textGrey,
                                  decoration: TextDecoration.lineThrough)),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class ProductRow extends StatelessWidget {
  final Product product;
  final int quantity;
  final VoidCallback onTap;
  final ValueChanged<int> onQuantityChanged;
  final ValueChanged<ProductVariant>? onVariantSelected;
  final ProductVariant? selectedVariant;
  final int Function(ProductVariant)? quantityForVariant;
  final int otherVariantQuantity;
  const ProductRow({
    super.key,
    required this.product,
    required this.quantity,
    required this.onTap,
    required this.onQuantityChanged,
    this.onVariantSelected,
    this.selectedVariant,
    this.quantityForVariant,
    this.otherVariantQuantity = 0,
  });

  @override
  Widget build(BuildContext context) {
    final ProductVariant? variant = selectedVariant ?? product.defaultVariant;
    final double displayPrice = variant?.price ?? product.price;
    final double displayMrp = variant?.mrp ?? product.mrp;
    final String displayUnit = (variant != null && variant.unit.isNotEmpty)
        ? variant.unit
        : product.unit;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              // Chhote phone par photo column chhota, text ko jagah mile
              width: (MediaQuery.sizeOf(context).width * 0.34)
                  .clamp(104.0, 132.0),
              child: Column(
                children: <Widget>[
                  Container(
                    color: Colors.white,
                    child: Opacity(
                      opacity: product.inStock ? 1 : 0.45,
                      child: ProductVisual(product: product, height: 104),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // ADD / stepper photo ke neeche, poora card ke andar
                  AddToCartButton(
                    product: product,
                    quantity: quantity,
                    onQuantityChanged: onQuantityChanged,
                    onVariantSelected: onVariantSelected,
                    quantityForVariant: quantityForVariant,
                    compact: true,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(product.displayBrand,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.textGrey)),
                  const SizedBox(height: 2),
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.inStock
                        ? '${variant != null ? '${variant.label} • ' : ''}per $displayUnit • ${product.supplierName}'
                            '${otherVariantQuantity > 0 ? ' • dusra pack cart mein: $otherVariantQuantity' : ''}'
                        : 'per $displayUnit • Out of stock',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 6),
                  productBadges(product),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(money(displayPrice),
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.navy)),
                      if (displayMrp > displayPrice) ...<Widget>[
                        const SizedBox(width: 6),
                        Text(money(displayMrp),
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textGrey,
                                decoration: TextDecoration.lineThrough)),
                      ],
                    ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cart ke liye "- qty +" pill stepper (bulk ke liye << >> bhi).
class QuantityStepper extends StatelessWidget {
  final int quantity;
  final ValueChanged<int> onChanged;
  final bool bulk;
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onChanged,
    this.bulk = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, String tip, VoidCallback onTap) => IconButton(
          onPressed: onTap,
          icon: Icon(icon, color: Colors.white, size: 17),
          tooltip: tip,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 36),
          style: IconButton.styleFrom(
              minimumSize: const Size(28, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap),
          visualDensity: VisualDensity.compact,
        );
    return Container(
      height: 38 * appTextScale(context).clamp(1.0, 1.3),
      decoration: BoxDecoration(
          color: AppColors.navy, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (bulk)
            btn(Icons.keyboard_double_arrow_left, '10 kam karo',
                () => onChanged(quantity - 10 < 0 ? 0 : quantity - 10)),
          btn(Icons.remove, 'Kam karo', () => onChanged(quantity - 1)),
          SizedBox(
            width: 34,
            child: Text('$quantity',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900)),
          ),
          btn(Icons.add, 'Aur add karo', () => onChanged(quantity + 1)),
          if (bulk)
            btn(Icons.keyboard_double_arrow_right, '10 aur add karo', () {
              final int old = quantity;
              final int next = old + 10;
              onChanged(next);
              if (next >= 20) {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Quantity $next ho gayi hai'),
                    duration: const Duration(seconds: 4),
                    behavior: SnackBarBehavior.floating,
                    action: SnackBarAction(
                      label: 'Undo',
                      onPressed: () => onChanged(old),
                    ),
                  ),
                );
              }
            }),
        ],
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final String label;
  final bool positive;
  const StatusChip({super.key, required this.label, this.positive = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: positive ? const Color(0xFFE2F5E9) : const Color(0xFFFFEFE0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: positive ? AppColors.green : AppColors.orange,
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: <Widget>[
          Container(
            width: 110,
            height: 110,
            decoration: const BoxDecoration(
                color: AppColors.lightBlue, shape: BoxShape.circle),
            child: Icon(icon, size: 52, color: AppColors.navy),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}

void showAddedSnackBar(BuildContext context, Product product) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('${product.name} cart mein add ho gaya'),
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
