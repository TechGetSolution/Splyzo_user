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
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: const TextStyle(
                  color: AppColors.orange,
                  fontWeight: FontWeight.w700,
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

class CategoryTile extends StatelessWidget {
  final Category category;
  final VoidCallback onTap;
  const CategoryTile({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: categoryColor(category.name),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                categoryIcon(category.name),
                color: AppColors.navy,
                size: 25,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              category.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SupplierCard extends StatelessWidget {
  final Supplier supplier;
  final VoidCallback onTap;
  const SupplierCard({super.key, required this.supplier, required this.onTap});

  @override
  Widget build(BuildContext context) {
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
            Container(
              height: 92,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[AppColors.navy, Color(0xFF14509E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  const Icon(Icons.storefront, color: Colors.white, size: 26),
                  const SizedBox(height: 4),
                  Text(
                    supplier.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    supplier.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      const Icon(Icons.star, size: 15, color: AppColors.orange),
                      const SizedBox(width: 3),
                      Text(
                        '${supplier.rating} (${supplier.reviews})',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textGrey),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${supplier.distanceKm} km',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textGrey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: supplier.openNow
                              ? const Color(0xFFE2F5E9)
                              : const Color(0xFFFBE7E7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          supplier.openNow ? 'Open' : 'Closed',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color:
                                supplier.openNow ? AppColors.green : Colors.red,
                          ),
                        ),
                      ),
                      if (supplier.verified) ...<Widget>[
                        const SizedBox(width: 6),
                        const Icon(Icons.verified,
                            size: 15, color: AppColors.orange),
                        const Text(' Verified',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.textGrey)),
                      ],
                    ],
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

class ProductVisual extends StatelessWidget {
  final Product product;
  final double height;
  const ProductVisual({super.key, required this.product, this.height = 90});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: categoryColor(product.categoryName),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        categoryIcon(product.categoryName),
        size: height * 0.45,
        color: AppColors.navy,
      ),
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
        Text(label,
            style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w800, color: fg)),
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

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Stack(children: <Widget>[
              Opacity(
                  opacity: product.inStock ? 1 : 0.45,
                  child: ProductVisual(product: product, height: 64)),
              if (!product.inStock)
                const Positioned.fill(
                    child: Center(
                        child: SmallBadge(
                            label: 'Out of Stock',
                            bg: Colors.red,
                            fg: Colors.white))),
            ]),
            const SizedBox(height: 8),
            productBadges(product),
            const SizedBox(height: 8),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              product.supplierName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
            const Spacer(),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('${money(product.price)} / ${product.unit}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.navy)),
                        if (product.mrp > product.price)
                          Text(money(product.mrp),
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textGrey,
                                  decoration: TextDecoration.lineThrough)),
                      ]),
                ),
                SizedBox(
                  height: 34,
                  child: ElevatedButton(
                    onPressed: product.inStock ? onAdd : null,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(58, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(product.inStock ? 'Add +' : 'Out of Stock',
                        style: const TextStyle(fontSize: 11)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ProductRow extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  const ProductRow({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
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
          children: <Widget>[
            SizedBox(
              width: 72,
              child: ProductVisual(product: product, height: 72),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.inStock
                        ? '${product.supplierName} • In stock'
                        : '${product.supplierName} • Out of stock',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 6),
                  productBadges(product),
                  const SizedBox(height: 6),
                  Row(children: <Widget>[
                    Text('${money(product.price)} / ${product.unit}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy)),
                    if (product.mrp > product.price) ...<Widget>[
                      const SizedBox(width: 8),
                      Text(money(product.mrp),
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textGrey,
                              decoration: TextDecoration.lineThrough)),
                    ],
                  ]),
                ],
              ),
            ),
            IconButton.filled(
              onPressed: product.inStock ? onAdd : null,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }
}

class QuantityStepper extends StatelessWidget {
  final int quantity;
  final ValueChanged<int> onChanged;
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton.outlined(
          onPressed: () => onChanged(quantity - 1),
          icon: const Icon(Icons.remove, size: 18),
          style: IconButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        SizedBox(
          width: 44,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
        ),
        IconButton.outlined(
          onPressed: () => onChanged(quantity + 1),
          icon: const Icon(Icons.add, size: 18),
          style: IconButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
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
          Icon(icon, size: 64, color: AppColors.textGrey),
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
