import 'package:flutter/material.dart';

import 'app_state.dart';
import 'models.dart';
import 'screens_features.dart';
import 'screens_order.dart';
import 'theme.dart';
import 'widgets.dart';

void openProduct(BuildContext context, AppState state, Product product) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ProductDetailScreen(state: state, product: product),
    ),
  );
}

void openCategory(BuildContext context, AppState state, Category category) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CategoryDetailScreen(state: state, category: category),
    ),
  );
}

void openCart(BuildContext context, AppState state) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CartScreen(
        state: state,
        onContinueShopping: () => Navigator.of(context).pop(),
      ),
    ),
  );
}

/// Cart mein item ho to har shopping screen ke neeche floating bar.
Widget floatingCart(BuildContext context, AppState state) {
  return FloatingCartBar(
    itemCount: state.cartCount,
    total: state.cartSubtotal,
    onTap: () => openCart(context, state),
  );
}

void openSupplier(BuildContext context, AppState state, Supplier supplier) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SupplierDetailScreen(state: state, supplier: supplier),
    ),
  );
}

// ---------------- Home ----------------

class HomeScreen extends StatelessWidget {
  final AppState state;
  final VoidCallback onOpenCategories;
  const HomeScreen({
    super.key,
    required this.state,
    required this.onOpenCategories,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (BuildContext context, Widget? _) {
        return Scaffold(
          bottomNavigationBar: floatingCart(context, state),
          appBar: AppBar(
            title: Row(
              children: <Widget>[
                const Icon(Icons.apartment, color: AppColors.orange),
                const SizedBox(width: 4),
                const Text('Splyzo'),
                const Spacer(),
                InkWell(
                  onTap: () => _editSite(context),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.lightBlue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(Icons.location_on,
                            size: 16, color: AppColors.orange),
                        const SizedBox(width: 4),
                        Text(
                          state.site,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        const Icon(Icons.arrow_drop_down, size: 18),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Koi nayi notification nahi hai')),
                    );
                  },
                  icon: const Icon(Icons.notifications_none),
                ),
              ],
            ),
          ),
          body: ResponsiveBody(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: <Widget>[
                const SizedBox(height: 12),
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SearchScreen(state: state),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: <Widget>[
                        Icon(Icons.search, color: AppColors.textGrey),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Search for cement, steel, paint...',
                            style: TextStyle(color: AppColors.textGrey),
                          ),
                        ),
                        Icon(Icons.mic_none, color: AppColors.textGrey),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: <Color>[AppColors.navyDark, Color(0xFF14509E)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '30 Minute Delivery\nBuilding Materials, Site Tak',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          height: 1.25,
                        ),
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Icon(Icons.verified,
                              color: AppColors.orange, size: 17),
                          SizedBox(width: 5),
                          Text('Verified Suppliers',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 12)),
                          SizedBox(width: 16),
                          Icon(Icons.local_shipping_outlined,
                              color: AppColors.orange, size: 17),
                          SizedBox(width: 5),
                          Text('30 Min Express',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 12)),
                        ],
                      ),
                      SizedBox(height: 14),
                      Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                        SmallBadge(
                            label: 'No Minimum Quantity',
                            bg: AppColors.orange,
                            fg: Colors.white,
                            icon: Icons.check_circle_outline),
                        SmallBadge(
                            label: 'Chhota order bhi chalega',
                            bg: Colors.white,
                            fg: AppColors.navy),
                        SmallBadge(
                            label: 'Coupon: SPLYZO10',
                            bg: Colors.white,
                            fg: AppColors.navy,
                            icon: Icons.local_offer_outlined),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(children: <Widget>[
                  _quickAction(context, Icons.calculate_outlined, 'Calculator',
                      () {
                    Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) =>
                            QuantityCalculatorScreen(state: state)));
                  }),
                  const SizedBox(width: 12),
                  _quickAction(
                      context, Icons.handyman_outlined, 'Expert Services', () {
                    Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => ExpertServicesScreen(state: state)));
                  }),
                  const SizedBox(width: 12),
                  _quickAction(context, Icons.local_offer_outlined, 'Offers',
                      () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text(
                            'Coupon SPLYZO10 se checkout par 10% off milega')));
                  }),
                ]),
                SectionTitle(
                  title: 'Nearby Suppliers',
                  actionLabel: 'See All →',
                  onAction: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => NearbySuppliersScreen(state: state),
                      ),
                    );
                  },
                ),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    final int cols = c.maxWidth >= 900
                        ? 4
                        : c.maxWidth >= 600
                            ? 3
                            : 2;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: state.suppliers.length > 4
                          ? 4
                          : state.suppliers.length,
                      itemBuilder: (BuildContext context, int i) {
                        final Supplier s = state.suppliers[i];
                        return SupplierCard(
                          supplier: s,
                          onTap: () => openSupplier(context, state, s),
                        );
                      },
                    );
                  },
                ),
                SectionTitle(
                  title: 'Shop by Category',
                  actionLabel: 'View All →',
                  onAction: onOpenCategories,
                ),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: gridColumns(c.maxWidth),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.88,
                      ),
                      itemCount: state.categories.length > 8
                          ? 8
                          : state.categories.length,
                      itemBuilder: (BuildContext context, int i) {
                        final Category cat = state.categories[i];
                        return CategoryTile(
                          category: cat,
                          onTap: () => _openCategory(context, cat),
                        );
                      },
                    );
                  },
                ),
                const SectionTitle(title: 'Best Sellers'),
                _productGrid(
                    context,
                    state.products
                        .where((Product p) => p.bestSeller)
                        .take(6)
                        .toList()),
                const SectionTitle(title: 'Limited Sale'),
                const LimitedSaleBanner(),
                const SizedBox(height: 14),
                _productGrid(
                    context,
                    (state.products
                            .where((Product p) =>
                                p.inStock && p.discountPercent >= 20)
                            .toList()
                          ..sort((Product a, Product b) =>
                              b.discountPercent.compareTo(a.discountPercent)))
                        .take(6)
                        .toList()),
                const SectionTitle(title: 'Trending Products'),
                _productGrid(
                    context,
                    state.products
                        .where((Product p) => p.trending)
                        .take(6)
                        .toList()),
                const SectionTitle(title: 'Offers For You'),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.orange, width: 1.4)),
                  child: const Row(children: <Widget>[
                    Icon(Icons.local_offer, color: AppColors.orange, size: 34),
                    SizedBox(width: 14),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                          Text('SPLYZO10 - 10% OFF',
                              style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.navy)),
                          SizedBox(height: 4),
                          Text(
                              'Checkout par ye coupon lagao. Max discount Rs 500. No minimum quantity.',
                              style: TextStyle(
                                  color: AppColors.textGrey, fontSize: 13)),
                        ])),
                  ]),
                ),
                const SectionTitle(title: 'Best Deals Near You'),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    final int cols = c.maxWidth >= 900
                        ? 5
                        : c.maxWidth >= 600
                            ? 4
                            : 2;
                    final List<Product> deals = state.products
                        .where((Product p) => p.inStock)
                        .take(6)
                        .toList();
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.60,
                      ),
                      itemCount: deals.length,
                      itemBuilder: (BuildContext context, int i) {
                        final Product p = deals[i];
                        return ProductCard(
                          product: p,
                          onTap: () => openProduct(context, state, p),
                          quantity: state.quantityOf(p.id),
                          onQuantityChanged: (int q) => state.setQuantity(p, q),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 24),
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BulkQuoteScreen(state: state),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Buying in bulk?',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Request a custom quote from local suppliers',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.receipt_long_outlined,
                            color: Colors.white, size: 34),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _quickAction(
      BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border)),
          child: Column(children: <Widget>[
            Icon(icon, color: AppColors.orange, size: 27),
            const SizedBox(height: 7),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                    fontSize: 12)),
          ]),
        ),
      ),
    );
  }

  Widget _productGrid(BuildContext context, List<Product> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final int cols = c.maxWidth >= 900
            ? 5
            : c.maxWidth >= 600
                ? 4
                : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.60),
          itemCount: items.length,
          itemBuilder: (BuildContext context, int i) {
            final Product p = items[i];
            return ProductCard(
              product: p,
              onTap: () => openProduct(context, state, p),
              quantity: state.quantityOf(p.id),
              onQuantityChanged: (int q) => state.setQuantity(p, q),
            );
          },
        );
      },
    );
  }

  void _openCategory(BuildContext context, Category cat) {
    openCategory(context, state, cat);
  }

  Future<void> _editSite(BuildContext context) async {
    final TextEditingController controller =
        TextEditingController(text: state.site);
    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Delivery site'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Example: Lal Bazar',
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 44)),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      state.updateProfile(siteName: result);
    }
  }
}

// ---------------- Categories ----------------

class CategoriesScreen extends StatefulWidget {
  final AppState state;
  const CategoriesScreen({super.key, required this.state});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  String _query = '';
  bool _sortByName = false;

  @override
  Widget build(BuildContext context) {
    final AppState state = widget.state;
    return AnimatedBuilder(
      animation: state,
      builder: (BuildContext context, Widget? _) {
        List<Category> cats = state.categories
            .where((Category c) =>
                c.name.toLowerCase().contains(_query.toLowerCase()))
            .toList();
        if (_sortByName) {
          cats.sort((Category a, Category b) => a.name.compareTo(b.name));
        }
        return Scaffold(
          bottomNavigationBar: floatingCart(context, state),
          appBar: AppBar(title: const Text('Shop by Category')),
          body: ResponsiveBody(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: <Widget>[
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        onChanged: (String v) => setState(() => _query = v),
                        decoration: const InputDecoration(
                          hintText: 'Building materials search karo...',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filled(
                      onPressed: () =>
                          setState(() => _sortByName = !_sortByName),
                      style: IconButton.styleFrom(
                        backgroundColor:
                            _sortByName ? AppColors.orange : AppColors.navy,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.tune),
                      tooltip: 'Filter / sort',
                    ),
                  ],
                ),
                SectionTitle(
                  title: 'All building materials',
                  actionLabel: '${cats.length} categories',
                  onAction: null,
                ),
                if (cats.isEmpty)
                  const EmptyState(
                    icon: Icons.search_off,
                    title: 'Koi category nahi mili',
                    subtitle: 'Dusra naam try karo, jaise cement ya paint.',
                  )
                else
                  LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints c) {
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                              gridColumns(c.maxWidth, phone: 3, tablet: 5),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.82,
                        ),
                        itemCount: cats.length,
                        itemBuilder: (BuildContext context, int i) {
                          final Category cat = cats[i];
                          return CategoryTile(
                            category: cat,
                            onTap: () => openCategory(context, state, cat),
                          );
                        },
                      );
                    },
                  ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Everything for\nyour next build',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                height: 1.3,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text('30 minute delivery • No minimum quantity',
                                style: TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ),
                      Icon(Icons.home_work_outlined,
                          color: Colors.white, size: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------- Category Detail (rail + grid) ----------------

/// Quick-commerce style category screen:
/// upar search + filter, left mein subcategory rail (real image + naam),
/// right mein 2-column product grid, har card par ADD TO CART stepper.
class CategoryDetailScreen extends StatefulWidget {
  final AppState state;
  final Category category;
  const CategoryDetailScreen({
    super.key,
    required this.state,
    required this.category,
  });

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  String _selectedSubId = ''; // '' = All
  String _query = '';
  String _filter = 'All';

  List<Product> get _products {
    final AppState state = widget.state;
    List<Product> list = _selectedSubId.isEmpty
        ? state.productsOfCategory(widget.category.id)
        : state.productsOfSubCategory(_selectedSubId);
    final String q = _query.toLowerCase();
    list = list.where((Product p) {
      final bool matches = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.subcategoryName.toLowerCase().contains(q) ||
          p.supplierName.toLowerCase().contains(q);
      if (!matches) return false;
      if (_filter == 'In stock') return p.inStock;
      if (_filter == 'Discount') return p.discountPercent > 0;
      return true;
    }).toList();
    if (_filter == 'Price: low to high') {
      list.sort((Product a, Product b) => a.price.compareTo(b.price));
    } else if (_filter == 'Price: high to low') {
      list.sort((Product a, Product b) => b.price.compareTo(a.price));
    } else if (_filter == 'Discount') {
      list.sort((Product a, Product b) =>
          b.discountPercent.compareTo(a.discountPercent));
    }
    return list;
  }

  Future<void> _openFilter() async {
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('Filter / Sort',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.navy)),
                const SizedBox(height: 12),
                ...<String>[
                  'All',
                  'In stock',
                  'Discount',
                  'Price: low to high',
                  'Price: high to low',
                ].map((String f) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(f),
                    trailing: _filter == f
                        ? const Icon(Icons.check_circle,
                            color: AppColors.orange)
                        : null,
                    onTap: () => Navigator.of(sheetContext).pop(f),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
    if (picked != null) setState(() => _filter = picked);
  }

  Widget _railItem({
    required String id,
    required String name,
    required String imageUrl,
  }) {
    final bool selected = _selectedSubId == id;
    return InkWell(
      onTap: () => setState(() => _selectedSubId = id),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFEFE0) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.orange : Colors.transparent,
            width: 1.6,
          ),
        ),
        child: Column(
          children: <Widget>[
            MaterialImage(
              imageUrl: imageUrl,
              fallbackName: name,
              height: 52,
              width: 52,
              radius: 14,
            ),
            const SizedBox(height: 6),
            Text(
              name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                height: 1.15,
                fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                color: selected ? AppColors.orange : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = widget.state;
    final Category category = widget.category;
    return AnimatedBuilder(
      animation: state,
      builder: (BuildContext context, Widget? _) {
        final List<SubCategory> subs =
            state.subCategoriesOfCategory(category.id);
        final List<Product> products = _products;
        return Scaffold(
          bottomNavigationBar: floatingCart(context, state),
          appBar: AppBar(title: Text(category.name)),
          body: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        onChanged: (String v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText: '${category.name} search karo...',
                          prefixIcon: const Icon(Icons.search),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filled(
                      onPressed: _openFilter,
                      style: IconButton.styleFrom(
                        backgroundColor: _filter == 'All'
                            ? AppColors.navy
                            : AppColors.orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.tune),
                      tooltip: 'Filter',
                    ),
                  ],
                ),
              ),
              if (_filter != 'All')
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    children: <Widget>[
                      Chip(
                        label: Text(_filter),
                        deleteIcon: const Icon(Icons.close, size: 16),
                        onDeleted: () => setState(() => _filter = 'All'),
                      ),
                      const SizedBox(width: 8),
                      Text('${products.length} products',
                          style: const TextStyle(
                              color: AppColors.textGrey, fontSize: 12.5)),
                    ],
                  ),
                ),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Left subcategory rail
                    Container(
                      width: 92,
                      color: Colors.white,
                      child: ListView(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        children: <Widget>[
                          _railItem(
                            id: '',
                            name: 'All',
                            imageUrl: category.imageUrl,
                          ),
                          ...subs.map((SubCategory sub) => _railItem(
                                id: sub.id,
                                name: sub.name,
                                imageUrl: sub.imageUrl,
                              )),
                        ],
                      ),
                    ),
                    const VerticalDivider(width: 1, color: AppColors.border),
                    // Right product grid
                    Expanded(
                      child: products.isEmpty
                          ? const EmptyState(
                              icon: Icons.inventory_2_outlined,
                              title: 'Yahan abhi product nahi hai',
                              subtitle: 'Dusri subcategory ya search try karo.',
                            )
                          : LayoutBuilder(
                              builder:
                                  (BuildContext context, BoxConstraints c) {
                                final int cols = c.maxWidth >= 800
                                    ? 4
                                    : c.maxWidth >= 520
                                        ? 3
                                        : 2;
                                return GridView.builder(
                                  padding:
                                      const EdgeInsets.fromLTRB(12, 12, 12, 28),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: cols,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.58,
                                  ),
                                  itemCount: products.length,
                                  itemBuilder: (BuildContext context, int i) {
                                    final Product p = products[i];
                                    return ProductCard(
                                      product: p,
                                      quantity: state.quantityOf(p.id),
                                      onTap: () =>
                                          openProduct(context, state, p),
                                      onQuantityChanged: (int q) =>
                                          state.setQuantity(p, q),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------- Product list (generic) ----------------

class ProductListScreen extends StatelessWidget {
  final AppState state;
  final String title;
  final List<Product> products;
  const ProductListScreen({
    super.key,
    required this.state,
    required this.title,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (BuildContext context, Widget? _) {
        return Scaffold(
          bottomNavigationBar: floatingCart(context, state),
          appBar: AppBar(title: Text(title)),
          body: ResponsiveBody(
            child: products.isEmpty
                ? const EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'Is category mein abhi product nahi hai',
                    subtitle: 'Dusri category try karo ya bulk quote bhejo.',
                  )
                : LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints c) {
                      final int cols = c.maxWidth >= 900
                          ? 5
                          : c.maxWidth >= 600
                              ? 4
                              : 2;
                      return GridView.builder(
                        padding: const EdgeInsets.only(top: 16, bottom: 32),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.58,
                        ),
                        itemCount: products.length,
                        itemBuilder: (BuildContext context, int i) {
                          final Product p = products[i];
                          return ProductCard(
                            product: p,
                            quantity: state.quantityOf(p.id),
                            onTap: () => openProduct(context, state, p),
                            onQuantityChanged: (int q) =>
                                state.setQuantity(p, q),
                          );
                        },
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}

// ---------------- Nearby Suppliers ----------------

class NearbySuppliersScreen extends StatefulWidget {
  final AppState state;
  const NearbySuppliersScreen({super.key, required this.state});

  @override
  State<NearbySuppliersScreen> createState() => _NearbySuppliersScreenState();
}

class _NearbySuppliersScreenState extends State<NearbySuppliersScreen> {
  String _filter = 'All suppliers';
  String _query = '';

  List<Supplier> get _filtered {
    List<Supplier> list = widget.state.suppliers.where((Supplier s) {
      final bool matchesQuery =
          s.name.toLowerCase().contains(_query.toLowerCase()) ||
              s.area.toLowerCase().contains(_query.toLowerCase());
      if (!matchesQuery) return false;
      if (_filter == 'Open now') return s.openNow;
      return true;
    }).toList();
    if (_filter == 'Top rated') {
      list.sort((Supplier a, Supplier b) => b.rating.compareTo(a.rating));
    } else {
      list.sort(
          (Supplier a, Supplier b) => a.distanceKm.compareTo(b.distanceKm));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = widget.state;
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Suppliers')),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: <Widget>[
            const SizedBox(height: 12),
            TextField(
              onChanged: (String v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Find suppliers near you',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: <String>['All suppliers', 'Open now', 'Top rated']
                  .map((String f) {
                return ChoiceChip(
                  label: Text(f),
                  selected: _filter == f,
                  onSelected: (_) => setState(() => _filter = f),
                  labelStyle: TextStyle(
                    color: _filter == f ? Colors.white : AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lightBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.location_on, color: AppColors.orange),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Delivering to ${state.site}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark),
                        ),
                        const Text(
                          'Results near your selected delivery site',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textGrey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SectionTitle(
              title: 'Recommended stores',
              actionLabel: 'Sorted by distance',
            ),
            if (_filtered.isEmpty)
              const EmptyState(
                icon: Icons.storefront_outlined,
                title: 'Koi supplier nahi mila',
                subtitle: 'Search ya filter change karke try karo.',
              )
            else
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints c) {
                  final int cols = c.maxWidth >= 900
                      ? 4
                      : c.maxWidth >= 600
                          ? 3
                          : 2;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: _filtered.length,
                    itemBuilder: (BuildContext context, int i) {
                      final Supplier s = _filtered[i];
                      return SupplierCard(
                        supplier: s,
                        onTap: () => openSupplier(context, state, s),
                      );
                    },
                  );
                },
              ),
            const SectionTitle(title: 'More ways to shop'),
            InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BulkQuoteScreen(state: state),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('Buying in bulk?',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900)),
                          SizedBox(height: 4),
                          Text('Request a custom quote',
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                    Icon(Icons.receipt_long_outlined,
                        color: Colors.white, size: 34),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Supplier Detail ----------------

class SupplierDetailScreen extends StatefulWidget {
  final AppState state;
  final Supplier supplier;
  const SupplierDetailScreen({
    super.key,
    required this.state,
    required this.supplier,
  });

  @override
  State<SupplierDetailScreen> createState() => _SupplierDetailScreenState();
}

class _SupplierDetailScreenState extends State<SupplierDetailScreen> {
  String _tab = 'Products';
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final AppState state = widget.state;
    final Supplier s = widget.supplier;
    final List<Product> products = state.productsOfSupplier(s.id);
    return AnimatedBuilder(
      animation: state,
      builder: (BuildContext context, Widget? _) {
        return Scaffold(
          bottomNavigationBar: floatingCart(context, state),
          appBar: AppBar(
            title: Text(s.name),
            actions: <Widget>[
              IconButton(
                onPressed: () => setState(() => _saved = !_saved),
                icon: Icon(
                  _saved ? Icons.favorite : Icons.favorite_border,
                  color: _saved ? Colors.red : AppColors.navy,
                ),
              ),
            ],
          ),
          body: ResponsiveBody(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: <Widget>[
                const SizedBox(height: 12),
                Container(
                  height: 170,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: <Color>[AppColors.navy, Color(0xFF14509E)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      const Icon(Icons.storefront,
                          color: Colors.white, size: 40),
                      const SizedBox(height: 8),
                      Text(
                        s.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Text(
                      s.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                      ),
                    ),
                    if (s.verified) ...<Widget>[
                      const SizedBox(width: 8),
                      const StatusChip(label: 'Verified', positive: false),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    const Icon(Icons.star, size: 16, color: AppColors.orange),
                    const SizedBox(width: 4),
                    Text('${s.rating} (${s.reviews} reviews)',
                        style: const TextStyle(color: AppColors.textGrey)),
                    const SizedBox(width: 12),
                    Text('${s.distanceKm} km away',
                        style: const TextStyle(color: AppColors.textGrey)),
                    const SizedBox(width: 12),
                    Text(
                      s.openNow ? 'Open now' : 'Closed',
                      style: TextStyle(
                        color: s.openNow ? AppColors.green : Colors.red,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: <String>['Products', 'About store', 'Reviews']
                      .map((String t) {
                    return ChoiceChip(
                      label: Text(t),
                      selected: _tab == t,
                      onSelected: (_) => setState(() => _tab = t),
                      labelStyle: TextStyle(
                        color: _tab == t ? Colors.white : AppColors.navy,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  }).toList(),
                ),
                if (_tab == 'Products') ...<Widget>[
                  const SectionTitle(title: 'Available materials'),
                  if (products.isEmpty)
                    const EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'Abhi koi product list nahi hai',
                      subtitle: 'Bulk quote bhej kar price pooch sakte ho.',
                    )
                  else
                    ...products.map((Product p) {
                      return ProductRow(
                        product: p,
                        onTap: () => openProduct(context, state, p),
                        quantity: state.quantityOf(p.id),
                        onQuantityChanged: (int q) => state.setQuantity(p, q),
                      );
                    }),
                ] else if (_tab == 'About store') ...<Widget>[
                  const SectionTitle(title: 'About store'),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(s.about,
                            style: const TextStyle(
                                color: AppColors.textDark, height: 1.5)),
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            const Icon(Icons.location_on_outlined,
                                size: 18, color: AppColors.orange),
                            const SizedBox(width: 6),
                            Text(s.area),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Row(
                          children: <Widget>[
                            Icon(Icons.schedule_outlined,
                                size: 18, color: AppColors.orange),
                            SizedBox(width: 6),
                            Text('Subah 8 baje - Raat 9 baje'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ] else ...<Widget>[
                  const SectionTitle(title: 'Reviews'),
                  ...<String>[
                    'Delivery time par ho gayi, cement quality achhi hai.',
                    'Price market se kam mila, staff helpful hai.',
                    'Bulk order par achha discount diya.',
                  ].map((String review) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: List<Widget>.generate(
                              5,
                              (int i) => const Icon(Icons.star,
                                  size: 16, color: AppColors.orange),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(review),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------- Search ----------------

class SearchScreen extends StatefulWidget {
  final AppState state;
  const SearchScreen({super.key, required this.state});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  String _filter = 'All';

  List<Product> get _results {
    List<Product> list = widget.state.products.where((Product p) {
      final String q = _query.toLowerCase();
      final bool matches = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.categoryName.toLowerCase().contains(q) ||
          p.supplierName.toLowerCase().contains(q);
      if (!matches) return false;
      if (_filter == 'In stock') return p.inStock;
      return true;
    }).toList();
    if (_filter == 'Price: low to high') {
      list.sort((Product a, Product b) => a.price.compareTo(b.price));
    } else if (_filter == 'Price: high to low') {
      list.sort((Product a, Product b) => b.price.compareTo(a.price));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = widget.state;
    return AnimatedBuilder(
      animation: state,
      builder: (BuildContext context, Widget? _) {
        return Scaffold(
          bottomNavigationBar: floatingCart(context, state),
          appBar: AppBar(title: const Text('Search materials')),
          body: ResponsiveBody(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: <Widget>[
                const SizedBox(height: 12),
                TextField(
                  autofocus: true,
                  onChanged: (String v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'cement, steel, paint...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <String>[
                    'All',
                    'In stock',
                    'Price: low to high',
                    'Price: high to low',
                  ].map((String f) {
                    return ChoiceChip(
                      label: Text(f),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                      labelStyle: TextStyle(
                        color: _filter == f ? Colors.white : AppColors.navy,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Text(
                  _query.isEmpty
                      ? 'Sab materials near ${state.site}'
                      : 'Results for "$_query" near ${state.site}',
                  style:
                      const TextStyle(color: AppColors.textGrey, fontSize: 13),
                ),
                const SizedBox(height: 14),
                if (_results.isEmpty)
                  const EmptyState(
                    icon: Icons.search_off,
                    title: 'Kuch nahi mila',
                    subtitle: 'Dusra naam try karo, jaise cement ya steel.',
                  )
                else
                  ..._results.map((Product p) {
                    return ProductRow(
                      product: p,
                      onTap: () => openProduct(context, state, p),
                      quantity: state.quantityOf(p.id),
                      onQuantityChanged: (int q) => state.setQuantity(p, q),
                    );
                  }),
                const SectionTitle(title: 'Browse more categories'),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: gridColumns(c.maxWidth, phone: 3),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.88,
                      ),
                      itemCount: state.categories.length > 8
                          ? 8
                          : state.categories.length,
                      itemBuilder: (BuildContext context, int i) {
                        final Category cat = state.categories[i];
                        return CategoryTile(
                          category: cat,
                          onTap: () => openCategory(context, state, cat),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------- Product Detail ----------------

class ProductDetailScreen extends StatefulWidget {
  final AppState state;
  final Product product;
  const ProductDetailScreen({
    super.key,
    required this.state,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _qty = 1;
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final Product p = widget.product;
    final Supplier? supplier = widget.state.supplierById(p.supplierId);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: <Widget>[
          IconButton(
            onPressed: () => setState(() => _saved = !_saved),
            icon: Icon(
              _saved ? Icons.favorite : Icons.favorite_border,
              color: _saved ? Colors.red : AppColors.orange,
            ),
          ),
        ],
      ),
      body: ResponsiveBody(
        maxWidth: 860,
        child: ListView(
          padding: const EdgeInsets.only(top: 16, bottom: 24),
          children: <Widget>[
            ProductVisual(product: p, height: 240),
            const SizedBox(height: 20),
            Text(
              'Construction / ${p.categoryName}',
              style: const TextStyle(color: AppColors.textGrey, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Text(
                    p.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                StatusChip(
                  label: p.inStock ? 'In stock' : 'Out of stock',
                  positive: p.inStock,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Text(
                  money(p.price),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.orange,
                  ),
                ),
                const SizedBox(width: 6),
                Text('/ ${p.unit}',
                    style: const TextStyle(color: AppColors.textGrey)),
              ],
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: supplier == null
                  ? null
                  : () => openSupplier(context, widget.state, supplier),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.storefront_outlined,
                        color: AppColors.navy),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Sold by ${p.supplierName}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark),
                          ),
                          Text(
                            supplier == null
                                ? 'Verified supplier'
                                : '★ ${supplier.rating} • ${supplier.distanceKm} km • Verified supplier',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textGrey),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.textGrey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Quantity',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                QuantityStepper(
                  quantity: _qty,
                  onChanged: (int v) {
                    if (v >= 1) setState(() => _qty = v);
                  },
                ),
                const SizedBox(width: 12),
                Text('${p.unit}(s)',
                    style: const TextStyle(color: AppColors.textGrey)),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              p.description,
              style: const TextStyle(
                  color: AppColors.textDark, height: 1.55, fontSize: 15),
            ),
            const SizedBox(height: 12),
            const Text(
              'Delivery estimate aur final charges delivery site choose karne ke baad calculate honge.',
              style: TextStyle(color: AppColors.textGrey, fontSize: 13),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: PrimaryButton(
            label: p.inStock
                ? 'Add to Cart • ${money(p.price * _qty)} →'
                : 'Out of Stock',
            onPressed: p.inStock
                ? () {
                    widget.state.addToCart(p, _qty);
                    showAddedSnackBar(context, p);
                    Navigator.of(context).pop();
                  }
                : null,
          ),
        ),
      ),
    );
  }
}
