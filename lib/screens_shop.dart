import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_state.dart';
import 'location_service.dart';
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
    productTypes: state.cartItemTypes,
    total: state.cartSubtotal,
    items: state.cartItems,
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

// ---------------- Location permission ----------------

/// Home page pehli baar khulte hi ye sheet: kyun location chahiye,
/// Allow aur Baad mein. Allow par OS permission maangte hain.
Future<void> showLocationPermissionSheet(
    BuildContext context, AppState state) async {
  state.locationPromptShown = true;
  final bool? allow = await showModalBottomSheet<bool>(
    context: context,
    isDismissible: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (BuildContext sheetContext) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                    color: AppColors.lightBlue, shape: BoxShape.circle),
                child: const Icon(Icons.location_on,
                    color: AppColors.orange, size: 38),
              ),
              const SizedBox(height: 16),
              const Text(
                'Apne paas ki dukaanen dekho',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.navy),
              ),
              const SizedBox(height: 8),
              const Text(
                'Apne paas ki dukaanen dekhne ke liye location allow karo. '
                'Hum aapke sabse nazdeek wale suppliers aur unka material '
                'sabse pehle dikhayenge, distance ke saath.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textGrey, height: 1.4),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(sheetContext).pop(true),
                  icon: const Icon(Icons.my_location),
                  label: const Text('Location Allow Karo',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(sheetContext).pop(false),
                child: const Text('Baad mein',
                    style: TextStyle(
                        color: AppColors.textGrey,
                        fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      );
    },
  );
  if (!context.mounted) return;
  if (allow == true) {
    await requestLocationWithFeedback(context, state);
  } else if (state.locationStatus == LocationStatus.unknown) {
    // Baad mein: app demo location par chalegi, banner se dobara hoga.
    state.setLocationStatus(LocationStatus.denied);
  }
}

/// Permission maango, location fetch karo, result ke hisaab se message do.
Future<void> requestLocationWithFeedback(
    BuildContext context, AppState state) async {
  final LocationResult r = await state.refreshLocation();
  if (!context.mounted) return;
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  switch (r.status) {
    case LocationStatus.granted:
      messenger.showSnackBar(SnackBar(
          content: Text(
              'Location mil gayi: ${state.locationLabel}. Paas ki dukaanen pehle dikh rahi hain.')));
      break;
    case LocationStatus.serviceOff:
      messenger.showSnackBar(SnackBar(
        content: const Text(
            'Phone ki location (GPS) band hai. Settings se on karo.'),
        action: SnackBarAction(
          label: 'Settings',
          onPressed: () => state.locationService.openLocationSettings(),
        ),
      ));
      break;
    case LocationStatus.deniedForever:
      messenger.showSnackBar(SnackBar(
        content: const Text(
            'Location permission band hai. App settings se allow karo.'),
        action: SnackBarAction(
          label: 'Settings',
          onPressed: () => state.locationService.openAppSettings(),
        ),
      ));
      break;
    case LocationStatus.denied:
      messenger.showSnackBar(const SnackBar(
          content: Text(
              'Location allow nahi hui. Abhi Lal Bazar ke paas ki dukaanen dikh rahi hain.')));
      break;
    default:
      messenger.showSnackBar(const SnackBar(
          content: Text('Location nahi mil paayi. Dobara try karo.')));
  }
}

/// Permission na mili ho to home par chhota banner: dobara on karne ke liye.
class LocationBanner extends StatelessWidget {
  final AppState state;
  const LocationBanner({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final LocationStatus st = state.locationStatus;
    if (st != LocationStatus.denied &&
        st != LocationStatus.deniedForever &&
        st != LocationStatus.serviceOff) {
      return const SizedBox.shrink();
    }
    final String msg = st == LocationStatus.serviceOff
        ? 'Phone ki location band hai. On karo, paas ki dukaanen dikhayenge.'
        : 'Location on karo, apne sabse paas ki dukaanen aur material pehle dekho.';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(children: <Widget>[
        const Icon(Icons.location_off_outlined, color: AppColors.orange),
        const SizedBox(width: 10),
        Expanded(
            child: Text(msg,
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                    fontSize: 12.5))),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () => requestLocationWithFeedback(context, state),
          style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 14)),
          child: const Text('Location on karo'),
        ),
      ]),
    );
  }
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
            titleSpacing: 16,
            title: Row(
              children: <Widget>[
                Expanded(
                  child: InkWell(
                    onTap: () => _addressSheet(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.location_on_outlined,
                              color: AppColors.orange, size: 26),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Text('Deliver to',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textGrey)),
                                Row(
                                  children: <Widget>[
                                    Flexible(
                                      child: Text(
                                        state.site,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: MediaQuery.sizeOf(context)
                                                        .width <
                                                    360
                                                ? 14.5
                                                : 16,
                                            fontWeight: FontWeight.w900,
                                            color: AppColors.navy),
                                      ),
                                    ),
                                    const Icon(Icons.keyboard_arrow_down,
                                        size: 20, color: AppColors.navy),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Availability pill: chhote phone par sirf "30 min",
                // taaki location ka naam kata na dikhe.
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: isStoreOpen()
                        ? AppColors.navy
                        : const Color(0xFF8A94A6),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(Icons.bolt, color: AppColors.orange, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        isStoreOpen()
                            ? (MediaQuery.sizeOf(context).width < 400
                                ? '30 min'
                                : '30 min delivery')
                            : storeOpensLabel(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          body: ResponsiveBody(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: <Widget>[
                const SizedBox(height: 12),
                LocationBanner(state: state),
                if (!isStoreOpen()) ...<Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3D6),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFF2C94C)),
                    ),
                    child: Row(children: <Widget>[
                      Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                            color: Colors.red, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(storeClosedMessage(),
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF7A4A00))),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                ],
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
                            'Search cement, steel, paint..',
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
                      Wrap(
                        spacing: 16,
                        runSpacing: 6,
                        children: <Widget>[
                          Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                            Icon(Icons.verified,
                                color: AppColors.orange, size: 17),
                            SizedBox(width: 5),
                            Flexible(
                              child: Text('Verified Suppliers',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 12)),
                            ),
                          ]),
                          Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                            Icon(Icons.local_shipping_outlined,
                                color: AppColors.orange, size: 17),
                            SizedBox(width: 5),
                            Flexible(
                              child: Text('30 Min Express',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 12)),
                            ),
                          ]),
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
                  _quickAction(
                      context, Icons.receipt_long_outlined, 'My Orders', () {
                    Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => OrdersScreen(state: state)));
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
                Text(
                  '${state.suppliers.length} verified dukaanen ${state.site} ke aas-paas • sabse nazdeek pehle',
                  style: const TextStyle(
                      color: AppColors.textGrey, fontSize: 12.5),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(builder: (BuildContext context, BoxConstraints bc) {
                  final double cardW = bc.maxWidth * 0.84 - 12;
                  return SizedBox(
                  height: supplierCardExtent(cardW, appTextScale(context)),
                  child: Builder(builder: (BuildContext context) {
                    final List<Supplier> sorted =
                        List<Supplier>.from(state.suppliers)
                          ..sort((Supplier a, Supplier b) =>
                              a.distanceKm.compareTo(b.distanceKm));
                    // PageView: snap hota hai, pehla card poora dikhta hai
                    // aur agla card thoda sa peek karta hai.
                    return PageView.builder(
                      controller: PageController(viewportFraction: 0.84),
                      padEnds: false,
                      itemCount: sorted.length,
                      itemBuilder: (BuildContext context, int i) {
                        final Supplier sup = sorted[i];
                        return Padding(
                          padding: EdgeInsets.only(
                              right: i == sorted.length - 1 ? 0 : 12),
                          child: SupplierCard(
                            supplier: sup,
                            onTap: () => openSupplier(context, state, sup),
                          ),
                        );
                      },
                    );
                  }),
                  );
                }),
                SectionTitle(
                  title: 'Popular Categories',
                  actionLabel: 'View All →',
                  onAction: onOpenCategories,
                ),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: categoryGridDelegate(
                        context: context,
                        width: c.maxWidth,
                        cols: c.maxWidth >= 900
                            ? 6
                            : c.maxWidth >= 600
                                ? 5
                                : 4,
                        spacing: 10,
                        mainSpacing: 12,
                      ),
                      itemCount: state.categories.length > 12
                          ? 12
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
                if (state.isLoading)
                  const ProductGridShimmer()
                else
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
                      gridDelegate: productGridDelegate(
                          context: context, width: c.maxWidth, cols: cols),
                      itemCount: deals.length,
                      itemBuilder: (BuildContext context, int i) {
                        final Product p = deals[i];
                        return ProductCard(
                          product: p,
                          onTap: () => openProduct(context, state, p),
                          quantity: state.displayQuantity(p),
                          onQuantityChanged: (int q) =>
                              state.setQuantity(p, q, state.displayVariant(p)),
                          onVariantSelected: (ProductVariant v) =>
                              state.addToCart(p, 1, v),
                          selectedVariant: state.displayVariant(p),
                          quantityForVariant: (ProductVariant v) =>
                              state.quantityOfVariant(p.id, v),
                          otherVariantQuantity: state.otherVariantQuantity(p),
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
          gridDelegate: productGridDelegate(
              context: context, width: c.maxWidth, cols: cols),
          itemCount: items.length,
          itemBuilder: (BuildContext context, int i) {
            final Product p = items[i];
            return ProductCard(
              product: p,
              onTap: () => openProduct(context, state, p),
              quantity: state.displayQuantity(p),
              onQuantityChanged: (int q) =>
                  state.setQuantity(p, q, state.displayVariant(p)),
              onVariantSelected: (ProductVariant v) => state.addToCart(p, 1, v),
              selectedVariant: state.displayVariant(p),
              quantityForVariant: (ProductVariant v) =>
                  state.quantityOfVariant(p.id, v),
              otherVariantQuantity: state.otherVariantQuantity(p),
            );
          },
        );
      },
    );
  }

  void _openCategory(BuildContext context, Category cat) {
    openCategory(context, state, cat);
  }

  /// "Deliver to" tap par address badalne ki sheet.
  Future<void> _addressSheet(BuildContext context) async {
    final TextEditingController controller = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                20, 16, 20, 24 + MediaQuery.of(sheetContext).viewInsets.bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('Delivery address choose karo',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.navy)),
                const SizedBox(height: 6),
                const Text('Material isi site par deliver hoga.',
                    style: TextStyle(color: AppColors.textGrey)),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await requestLocationWithFeedback(context, state);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.lightBlue,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.orange, width: 1.4),
                    ),
                    child: Row(children: <Widget>[
                      const Icon(Icons.my_location, color: AppColors.orange),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text('Use current location',
                                style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.navy)),
                            Text(
                                state.hasUserLocation
                                    ? state.locationLabel
                                    : 'GPS se apni jagah ke paas ki dukaanen dekho',
                                style: const TextStyle(
                                    color: AppColors.textGrey, fontSize: 12)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.navy),
                    ]),
                  ),
                ),
                ...state.savedAddresses.map((String a) {
                  final bool selected = a == state.site;
                  return InkWell(
                    onTap: () {
                      state.selectAddress(a);
                      Navigator.of(sheetContext).pop();
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color:
                                selected ? AppColors.orange : AppColors.border,
                            width: selected ? 1.8 : 1),
                      ),
                      child: Row(children: <Widget>[
                        Icon(Icons.location_on,
                            color: selected
                                ? AppColors.orange
                                : AppColors.textGrey),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Text(a,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textDark))),
                        if (selected)
                          const Icon(Icons.check_circle,
                              color: AppColors.orange),
                      ]),
                    ),
                  );
                }),
                const SizedBox(height: 6),
                Row(children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        hintText: 'Naya address / site naam',
                        prefixIcon: Icon(Icons.add_location_alt_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        if (controller.text.trim().isEmpty) return;
                        state.selectAddress(controller.text);
                        Navigator.of(sheetContext).pop();
                      },
                      style: ElevatedButton.styleFrom(
                          minimumSize: const Size(84, 52)),
                      child: const Text('Add'),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        );
      },
    );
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
        // Hamesha popular order: Cement, Bricks, Steel, Sand,
        // Building Materials... pehle. Alphabetical kabhi nahi.
        cats = AppState.sortCategoriesPopular(cats);
        return Scaffold(
          bottomNavigationBar: floatingCart(context, state),
          appBar: AppBar(title: const Text('Category')),
          body: ResponsiveBody(
            child: ListView(
              // View Cart pill aakhri row ko na dhake
              padding: const EdgeInsets.only(bottom: 120),
              children: <Widget>[
                const SizedBox(height: 12),
                TextField(
                  onChanged: (String v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Building materials search karo...',
                    prefixIcon: Icon(Icons.search),
                  ),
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
                        gridDelegate: categoryGridDelegate(
                          context: context,
                          width: c.maxWidth,
                          cols: gridColumns(c.maxWidth, phone: 4, tablet: 6),
                          spacing: 16,
                          mainSpacing: 18,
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
  bool _showSearch = false;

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
      list.sort((Product a, Product b) => (a.defaultVariant?.price ?? a.price)
          .compareTo(b.defaultVariant?.price ?? b.price));
    } else if (_filter == 'Price: high to low') {
      list.sort((Product a, Product b) => (b.defaultVariant?.price ?? b.price)
          .compareTo(a.defaultVariant?.price ?? a.price));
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: BorderSide(
                color: selected ? AppColors.orange : Colors.transparent,
                width: 4),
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

  Widget _suggestCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF2C94C)),
      ),
      child: Column(
        children: <Widget>[
          const Text("Didn't find what you were looking for?",
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textDark)),
          const SizedBox(height: 8),
          const Text(
            'Suggest a product and our sourcing team will try to add it to our catalog.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textGrey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _suggestForm(context),
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  minimumSize: const Size.fromHeight(50)),
              child: const Text('Suggest a product'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _suggestForm(BuildContext context) async {
    final TextEditingController name = TextEditingController();
    final TextEditingController note = TextEditingController();
    String categoryName = widget.category.name;
    final bool? submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheet) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20,
                    24 + MediaQuery.of(sheetContext).viewInsets.bottom),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text('Product suggest karo',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.navy)),
                    const SizedBox(height: 16),
                    TextField(
                      controller: name,
                      decoration: const InputDecoration(
                        labelText: 'Product ka naam *',
                        hintText: 'Jaise: 25kg White Cement',
                        prefixIcon: Icon(Icons.inventory_2_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: categoryName,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: widget.state.categories
                          .map((Category c) => DropdownMenuItem<String>(
                              value: c.name, child: Text(c.name)))
                          .toList(),
                      onChanged: (String? v) =>
                          setSheet(() => categoryName = v ?? categoryName),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: note,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Photo / detail note',
                        hintText:
                            'Brand, size ya photo ka detail likho (photo baad mein bhej sakte ho)',
                        prefixIcon: Icon(Icons.photo_camera_outlined),
                      ),
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: 'Submit suggestion',
                      onPressed: () {
                        if (name.text.trim().isEmpty) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                              const SnackBar(
                                  content:
                                      Text('Product ka naam zaroori hai')));
                          return;
                        }
                        Navigator.of(sheetContext).pop(true);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (submitted == true && context.mounted) {
      await widget.state.suggestProduct(<String, dynamic>{
        'productName': name.text.trim(),
        'category': categoryName,
        'note': note.text.trim(),
      });
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) => AlertDialog(
          icon:
              const Icon(Icons.check_circle, color: AppColors.green, size: 48),
          title: const Text('Thank you!'),
          content: const Text(
              'Aapka suggestion mil gaya. Hamari sourcing team ise catalog mein add karne ki koshish karegi.'),
          actions: <Widget>[
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: ElevatedButton.styleFrom(minimumSize: const Size(90, 44)),
              child: const Text('Theek hai'),
            ),
          ],
        ),
      );
    }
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
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.navy)),
                const Text('Select product to add',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textGrey)),
              ],
            ),
            actions: <Widget>[
              IconButton(
                onPressed: () => setState(() => _showSearch = !_showSearch),
                icon: const Icon(Icons.search),
                tooltip: 'Search',
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              if (_showSearch)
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
                      width: 84,
                      color: const Color(0xFFF4F6FA),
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
                          ? ListView(children: <Widget>[
                              const EmptyState(
                                icon: Icons.inventory_2_outlined,
                                title: 'Yahan abhi product nahi hai',
                                subtitle:
                                    'Dusri subcategory ya search try karo.',
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(12, 0, 12, 28),
                                child: _suggestCard(context),
                              ),
                            ])
                          : LayoutBuilder(
                              builder:
                                  (BuildContext context, BoxConstraints c) {
                                final int cols = c.maxWidth >= 800
                                    ? 4
                                    : c.maxWidth >= 520
                                        ? 3
                                        : c.maxWidth >= 250
                                            ? 2
                                            : 1;
                                return ListView(
                                  padding: const EdgeInsets.fromLTRB(
                                      12, 12, 12, 120),
                                  children: <Widget>[
                                    GridView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      gridDelegate: productGridDelegate(
                                          context: context,
                                          width: c.maxWidth - 24,
                                          cols: cols,
                                          showSupplier: false),
                                      itemCount: products.length,
                                      itemBuilder:
                                          (BuildContext context, int i) {
                                        final Product p = products[i];
                                        return ProductCard(
                                          product: p,
                                          showSupplier: false,
                                          quantity: state.displayQuantity(p),
                                          onTap: () =>
                                              openProduct(context, state, p),
                                          onQuantityChanged: (int q) =>
                                              state.setQuantity(p, q,
                                                  state.displayVariant(p)),
                                          onVariantSelected:
                                              (ProductVariant v) =>
                                                  state.addToCart(p, 1, v),
                                          selectedVariant:
                                              state.displayVariant(p),
                                          quantityForVariant:
                                              (ProductVariant v) => state
                                                  .quantityOfVariant(p.id, v),
                                          otherVariantQuantity:
                                              state.otherVariantQuantity(p),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 18),
                                    _suggestCard(context),
                                  ],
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
                        gridDelegate: productGridDelegate(
                            context: context, width: c.maxWidth, cols: cols),
                        itemCount: products.length,
                        itemBuilder: (BuildContext context, int i) {
                          final Product p = products[i];
                          return ProductCard(
                            product: p,
                            quantity: state.displayQuantity(p),
                            onTap: () => openProduct(context, state, p),
                            onQuantityChanged: (int q) => state.setQuantity(
                                p, q, state.displayVariant(p)),
                            onVariantSelected: (ProductVariant v) =>
                                state.addToCart(p, 1, v),
                            selectedVariant: state.displayVariant(p),
                            quantityForVariant: (ProductVariant v) =>
                                state.quantityOfVariant(p.id, v),
                            otherVariantQuantity: state.otherVariantQuantity(p),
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
//
// NOTE (real map ke liye jagah): Abhi map drawn view hai - user beech
// mein, suppliers ke pins distance ke hisaab se. Real launch par yahan
// Google Maps SDK + supplier/user ke asli lat/lng jodein; list, filter
// aur card waisa hi rahega, sirf _SuppliersMap widget badalna hoga.

class NearbySuppliersScreen extends StatefulWidget {
  final AppState state;
  const NearbySuppliersScreen({super.key, required this.state});

  @override
  State<NearbySuppliersScreen> createState() => _NearbySuppliersScreenState();
}

class _NearbySuppliersScreenState extends State<NearbySuppliersScreen> {
  String _filter = 'All';
  String _category = 'All Categories';
  String _query = '';
  bool _mapView = true;

  List<Supplier> get _filtered {
    List<Supplier> list = widget.state.suppliers.where((Supplier s) {
      final bool matchesQuery =
          s.name.toLowerCase().contains(_query.toLowerCase()) ||
              s.area.toLowerCase().contains(_query.toLowerCase()) ||
              s.categories.any(
                  (String c) => c.toLowerCase().contains(_query.toLowerCase()));
      if (!matchesQuery) return false;
      if (_category != 'All Categories' && !s.categories.contains(_category)) {
        return false;
      }
      if (_filter == 'Open Now') return supplierOpenNow(s);
      return true;
    }).toList();
    if (_filter == 'Top Rated') {
      list.sort((Supplier a, Supplier b) => b.rating.compareTo(a.rating));
    } else if (_filter == 'Fastest') {
      list.sort(
          (Supplier a, Supplier b) => a.deliveryMins.compareTo(b.deliveryMins));
    } else {
      // Default: distance se sort, sabse nazdeek pehle.
      list.sort(
          (Supplier a, Supplier b) => a.distanceKm.compareTo(b.distanceKm));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = widget.state;
    final List<Supplier> suppliers = _filtered;
    return AnimatedBuilder(
      animation: state,
      builder: (BuildContext context, Widget? _) {
        return Scaffold(
          bottomNavigationBar: floatingCart(context, state),
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text('Nearby Suppliers',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.navy)),
                Text('${state.suppliers.length} dukaanen ${state.site} ke paas',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textGrey)),
              ],
            ),
            actions: <Widget>[
              IconButton(
                tooltip: 'Location refresh karo',
                icon: state.locationStatus == LocationStatus.fetching
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.4))
                    : const Icon(Icons.my_location, color: AppColors.orange),
                onPressed: () => requestLocationWithFeedback(context, state),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: SegmentedButton<bool>(
                  segments: const <ButtonSegment<bool>>[
                    ButtonSegment<bool>(
                        value: true,
                        icon: Icon(Icons.map_outlined, size: 17),
                        label: Text('Map')),
                    ButtonSegment<bool>(
                        value: false,
                        icon: Icon(Icons.list, size: 17),
                        label: Text('List')),
                  ],
                  selected: <bool>{_mapView},
                  onSelectionChanged: (Set<bool> v) =>
                      setState(() => _mapView = v.first),
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: AppColors.navy,
                    selectedForegroundColor: Colors.white,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
            ],
          ),
          body: ResponsiveBody(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: <Widget>[
                const SizedBox(height: 12),
                TextField(
                  onChanged: (String v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Supplier ya area search karo...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <String>[
                      'All',
                      'Open Now',
                      'Top Rated',
                      'Fastest'
                    ].map((String f) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(f),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                          labelStyle: TextStyle(
                            color: _filter == f ? Colors.white : AppColors.navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <String>[
                      'All Categories',
                      ...state.categories.map((Category c) => c.name),
                    ].map((String c) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(c),
                          selected: _category == c,
                          onSelected: (_) => setState(() => _category = c),
                          labelStyle: TextStyle(
                            color:
                                _category == c ? Colors.white : AppColors.navy,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                if (_mapView) ...<Widget>[
                  _SuppliersMap(
                    suppliers: suppliers,
                    site: state.site,
                    userLatitude: state.userLatitude,
                    userLongitude: state.userLongitude,
                    onTapSupplier: (Supplier s) =>
                        openSupplier(context, state, s),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Pin par tap karo supplier kholne ke liye • neeche list distance ke order mein hai',
                    style: TextStyle(color: AppColors.textGrey, fontSize: 12),
                  ),
                ],
                SectionTitle(
                  title: 'Aas-paas ki dukaanen',
                  actionLabel: _filter == 'Top Rated'
                      ? 'Top rated pehle'
                      : _filter == 'Fastest'
                          ? 'Fastest pehle'
                          : 'Sabse nazdeek pehle',
                ),
                if (suppliers.isEmpty)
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
                        gridDelegate: supplierGridDelegate(
                            context: context, width: c.maxWidth, cols: cols),
                        itemCount: suppliers.length,
                        itemBuilder: (BuildContext context, int i) {
                          final Supplier sup = suppliers[i];
                          return SupplierCard(
                            supplier: sup,
                            onTap: () => openSupplier(context, state, sup),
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
      },
    );
  }
}

/// Map view: user beech mein, suppliers ke pins distance ke saath.
class _SuppliersMap extends StatelessWidget {
  final List<Supplier> suppliers;
  final String site;
  final double? userLatitude;
  final double? userLongitude;
  final ValueChanged<Supplier> onTapSupplier;
  const _SuppliersMap({
    required this.suppliers,
    required this.site,
    required this.onTapSupplier,
    this.userLatitude,
    this.userLongitude,
  });

  /// Supplier pin ki position: user ki asli location se direction
  /// (bearing) aur distance ke hisaab se. Coordinates na hon to
  /// index se angle bana lete hain.
  Offset _pinPos(int i, Supplier s, Size size) {
    final double maxDist = suppliers.isEmpty
        ? 1
        : suppliers
            .map((Supplier e) => e.distanceKm)
            .reduce((double a, double b) => math.max(a, b));
    final double r =
        0.16 + 0.30 * (s.distanceKm / (maxDist == 0 ? 1 : maxDist));
    double angle = -math.pi / 2 + i * (2 * math.pi / 8) + 0.35;
    if (userLatitude != null &&
        userLongitude != null &&
        s.latitude != null &&
        s.longitude != null) {
      final double dx = (s.longitude! - userLongitude!) *
          math.cos(userLatitude! * math.pi / 180);
      final double dy = s.latitude! - userLatitude!;
      if (dx != 0 || dy != 0) angle = math.atan2(-dy, dx);
    }
    return Offset(
      size.width * (0.5 + r * math.cos(angle)),
      size.height * (0.5 + r * math.sin(angle) * 1.15),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 330,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 5))
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          final Size size = Size(c.maxWidth, c.maxHeight);
          return Stack(
            children: <Widget>[
              Positioned.fill(
                child: CustomPaint(painter: _SuppliersMapPainter()),
              ),
              // User location beech mein
              Positioned(
                left: size.width / 2 - 52,
                top: size.height / 2 - 26,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.navy,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                              color: Colors.black38,
                              blurRadius: 8,
                              offset: Offset(0, 3))
                        ],
                      ),
                      child: const Icon(Icons.my_location,
                          color: Colors.white, size: 22),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999)),
                      child: Text('Aap • $site',
                          style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              color: AppColors.navy)),
                    ),
                  ],
                ),
              ),
              // Supplier pins
              for (int i = 0; i < suppliers.length; i++)
                Builder(builder: (BuildContext context) {
                  final Supplier s = suppliers[i];
                  final Offset pos = _pinPos(i, s, size);
                  return Positioned(
                    left: pos.dx - 34,
                    top: pos.dy - 30,
                    child: InkWell(
                      onTap: () => onTapSupplier(s),
                      borderRadius: BorderRadius.circular(14),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: supplierOpenNow(s)
                                  ? AppColors.orange
                                  : Colors.grey,
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.white, width: 2.5),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 6,
                                    offset: Offset(0, 3))
                              ],
                            ),
                            child: const Icon(Icons.storefront,
                                color: Colors.white, size: 19),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppColors.border)),
                            child: Text(s.distanceLabel,
                                style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.navy)),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

class _SuppliersMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFFEAF3E4));
    final Paint block = Paint()..color = const Color(0xFFDCE8D2);
    final List<Rect> blocks = <Rect>[
      Rect.fromLTWH(size.width * 0.04, size.height * 0.06, size.width * 0.22,
          size.height * 0.18),
      Rect.fromLTWH(size.width * 0.72, size.height * 0.05, size.width * 0.24,
          size.height * 0.16),
      Rect.fromLTWH(size.width * 0.05, size.height * 0.72, size.width * 0.24,
          size.height * 0.20),
      Rect.fromLTWH(size.width * 0.70, size.height * 0.74, size.width * 0.26,
          size.height * 0.18),
    ];
    for (final Rect r in blocks) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(r, const Radius.circular(10)), block);
    }
    canvas.drawCircle(Offset(size.width * 0.88, size.height * 0.45),
        size.width * 0.07, Paint()..color = const Color(0xFFBFE3B4));
    canvas.drawCircle(Offset(size.width * 0.12, size.height * 0.45),
        size.width * 0.06, Paint()..color = const Color(0xFFBFE3B4));
    // Distance rings user ke chaaron taraf
    final Offset center = Offset(size.width / 2, size.height / 2);
    for (final double f in <double>[0.18, 0.34, 0.50]) {
      canvas.drawCircle(
          center,
          size.width * f,
          Paint()
            ..color = AppColors.navy.withValues(alpha: 0.14)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6);
    }
    // Sadkein
    final Paint roadEdge = Paint()
      ..color = const Color(0xFFD5DECF)
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round;
    final Paint road = Paint()
      ..color = Colors.white
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    final List<List<Offset>> roads = <List<Offset>>[
      <Offset>[
        Offset(0, size.height * 0.5),
        Offset(size.width, size.height * 0.5)
      ],
      <Offset>[
        Offset(size.width * 0.5, 0),
        Offset(size.width * 0.5, size.height)
      ],
      <Offset>[
        Offset(0, size.height * 0.22),
        Offset(size.width, size.height * 0.22)
      ],
      <Offset>[
        Offset(0, size.height * 0.80),
        Offset(size.width, size.height * 0.80)
      ],
      <Offset>[
        Offset(size.width * 0.22, 0),
        Offset(size.width * 0.22, size.height)
      ],
      <Offset>[
        Offset(size.width * 0.78, 0),
        Offset(size.width * 0.78, size.height)
      ],
    ];
    for (final List<Offset> r in roads) {
      canvas.drawLine(r[0], r[1], roadEdge);
    }
    for (final List<Offset> r in roads) {
      canvas.drawLine(r[0], r[1], road);
    }
  }

  @override
  bool shouldRepaint(_SuppliersMapPainter old) => false;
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
                Stack(
                  children: <Widget>[
                    MaterialImage(
                      imageUrl: s.imageUrl,
                      fallbackName: s.categories.isNotEmpty
                          ? s.categories.first
                          : 'Cement',
                      height: 190,
                      radius: 20,
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: SmallBadge(
                          label: supplierStatusLabel(s),
                          bg: supplierOpenNow(s) ? AppColors.green : Colors.red,
                          fg: Colors.white),
                    ),
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: SmallBadge(
                          label: '${s.deliveryMins} min delivery',
                          bg: Colors.white,
                          fg: AppColors.green,
                          icon: Icons.bolt),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        s.name,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    if (s.verified)
                      const StatusChip(label: 'Verified', positive: false),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: <Widget>[
                    Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                      const Icon(Icons.star, size: 16, color: AppColors.orange),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text('${s.rating} (${s.reviews} reviews)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.textGrey)),
                      ),
                    ]),
                    Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                      const Icon(Icons.location_on,
                          size: 16, color: AppColors.orange),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text('${s.distanceLabel} away • ${s.area}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w700)),
                      ),
                    ]),
                    Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                      const Icon(Icons.schedule_outlined,
                          size: 16, color: AppColors.orange),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(s.timing,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.textGrey)),
                      ),
                    ]),
                  ],
                ),
                if (s.categories.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: s.categories
                        .map((String c) => SmallBadge(
                            label: c,
                            bg: AppColors.lightBlue,
                            fg: AppColors.navy))
                        .toList(),
                  ),
                ],
                const SizedBox(height: 16),
                Row(children: <Widget>[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Demo mode: real call launch par supplier ke number se judegi')),
                        );
                      },
                      icon: const Icon(Icons.call),
                      label: const Text('Call karo'),
                      style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  'Directions: ${s.name}, ${s.area} (${s.distanceLabel}) - real map launch par khulega')),
                        );
                      },
                      icon: const Icon(Icons.directions_outlined),
                      label: const Text('Directions'),
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50)),
                    ),
                  ),
                ]),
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
                        quantity: state.displayQuantity(p),
                        onQuantityChanged: (int q) =>
                            state.setQuantity(p, q, state.displayVariant(p)),
                        onVariantSelected: (ProductVariant v) =>
                            state.addToCart(p, 1, v),
                        selectedVariant: state.displayVariant(p),
                        quantityForVariant: (ProductVariant v) =>
                            state.quantityOfVariant(p.id, v),
                        otherVariantQuantity: state.otherVariantQuantity(p),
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
      list.sort((Product a, Product b) => (a.defaultVariant?.price ?? a.price)
          .compareTo(b.defaultVariant?.price ?? b.price));
    } else if (_filter == 'Price: high to low') {
      list.sort((Product a, Product b) => (b.defaultVariant?.price ?? b.price)
          .compareTo(a.defaultVariant?.price ?? a.price));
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
                      quantity: state.displayQuantity(p),
                      onQuantityChanged: (int q) =>
                          state.setQuantity(p, q, state.displayVariant(p)),
                      onVariantSelected: (ProductVariant v) =>
                          state.addToCart(p, 1, v),
                      selectedVariant: state.displayVariant(p),
                      quantityForVariant: (ProductVariant v) =>
                          state.quantityOfVariant(p.id, v),
                      otherVariantQuantity: state.otherVariantQuantity(p),
                    );
                  }),
                const SectionTitle(title: 'Browse more categories'),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: categoryGridDelegate(
                        context: context,
                        width: c.maxWidth,
                        cols: gridColumns(c.maxWidth, phone: 3),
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
  bool _saved = false;
  ProductVariant? _variant;

  @override
  void initState() {
    super.initState();
    // Wahi pack khule jo card par dikh raha tha / cart mein hai,
    // taaki quantity har screen par ek hi dikhe.
    _variant = widget.state.displayVariant(widget.product);
  }

  double get _unitPrice => _variant?.price ?? widget.product.price;

  /// Selected pack ki cart quantity — stepper hamesha yahi dikhata hai.
  int get _cartQty =>
      widget.state.quantityOfVariant(widget.product.id, _variant);

  @override
  Widget build(BuildContext context) {
    final Product p = widget.product;
    final Supplier? supplier = widget.state.supplierById(p.supplierId);
    return AnimatedBuilder(
      animation: widget.state,
      builder: (BuildContext context, Widget? _) {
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
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: ProductVisual(product: p, height: 300),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '${p.displayBrand} • Construction / ${p.categoryName}',
                  style:
                      const TextStyle(color: AppColors.textGrey, fontSize: 13),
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
                      money(_unitPrice),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: AppColors.orange,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                        '/ ${_variant?.unit.isNotEmpty == true ? _variant!.unit : p.unit}',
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
                        const Icon(Icons.chevron_right,
                            color: AppColors.textGrey),
                      ],
                    ),
                  ),
                ),
                if (p.hasVariants) ...<Widget>[
                  const SizedBox(height: 20),
                  const Text(
                    'Pack size choose karo',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: p.variants.map((ProductVariant v) {
                      final bool selected = _variant?.id == v.id;
                      return InkWell(
                        onTap: () => setState(() => _variant = v),
                        borderRadius: BorderRadius.circular(14),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFFFFEFE0)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: selected
                                    ? AppColors.orange
                                    : AppColors.border,
                                width: selected ? 1.8 : 1),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(v.label,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textDark)),
                              if (widget.state.quantityOfVariant(p.id, v) >
                                  0) ...<Widget>[
                                const SizedBox(height: 4),
                                SmallBadge(
                                    label:
                                        'Cart: ${widget.state.quantityOfVariant(p.id, v)}',
                                    bg: AppColors.navy,
                                    fg: Colors.white),
                              ],
                              const SizedBox(height: 2),
                              Text(money(v.price),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.navy,
                                      fontSize: 13)),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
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
                if (_cartQty > 0)
                  Row(
                    children: <Widget>[
                      QuantityStepper(
                        quantity: _cartQty,
                        onChanged: (int v) => widget.state
                            .setQuantity(p, v < 0 ? 0 : v, _variant),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${_variant?.label ?? ''} cart mein hai • '
                          '${money(_unitPrice * _cartQty)}'
                          '${widget.state.otherVariantQuantity(p) > 0 && _variant?.id == widget.state.displayVariant(p)?.id ? ' • dusra pack cart mein: ${widget.state.otherVariantQuantity(p)}' : ''}',
                          style: const TextStyle(color: AppColors.textGrey),
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    p.hasVariants
                        ? 'Pack size choose karke neeche Add to Cart dabao.'
                        : 'Neeche Add to Cart dabao.',
                    style: const TextStyle(color: AppColors.textGrey),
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
          // Product detail par View Cart pill nahi dikhate, taaki
          // Add to Cart button ke upar overlap na ho.
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: PrimaryButton(
                    label: !p.inStock
                        ? 'Out of Stock'
                        : (_cartQty > 0
                            ? 'View Cart • ${money(widget.state.cartSubtotal)} →'
                            : 'Add to Cart • ${money(_unitPrice)} →'),
                    onPressed: !p.inStock
                        ? null
                        : (_cartQty > 0
                            ? () => openCart(context, widget.state)
                            : () => widget.state.addToCart(p, 1, _variant)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
