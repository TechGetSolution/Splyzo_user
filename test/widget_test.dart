import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splyzo_customer/app_state.dart';
import 'package:splyzo_customer/demo_data.dart';
import 'package:splyzo_customer/location_service.dart';
import 'package:splyzo_customer/models.dart';
import 'package:splyzo_customer/screens_features.dart';
import 'package:splyzo_customer/screens_order.dart';
import 'package:splyzo_customer/screens_shop.dart';
import 'package:splyzo_customer/shell.dart';
import 'package:splyzo_customer/widgets.dart';

void main() {
  test('money Indian format aur store timing ek sach', () {
    expect(money(175610), '₹1,75,610');
    expect(money(12345678), '₹1,23,45,678');
    expect(money(999), '₹999');
    expect(isStoreOpen(DateTime(2026, 12, 25, 7)), isFalse);
    expect(storeOpensLabel(DateTime(2026, 12, 25, 7)), 'Opens 8 AM');
    expect(isStoreOpen(DateTime(2026, 12, 25, 10)), isTrue);
    // Category popular order + Building Materials maujood
    final List<String> ids =
        AppState.sortCategoriesPopular(demoCategories.reversed.toList())
            .map((Category c) => c.id)
            .toList();
    expect(ids.take(9).toList(), <String>[
      'cement',
      'bricks',
      'steel',
      'sand',
      'building-materials',
      'paint',
      'electrical',
      'plumbing',
      'tiles'
    ]);
    // Backend wali 'cat-' id aur alag naam par bhi popular order pakka
    final List<Category> backendCats = <Category>[
      const Category(id: 'cat-adhesive', name: 'Adhesive & Sealants'),
      const Category(id: 'cat-tiles', name: 'Tiles'),
      const Category(id: 'cat-cement', name: 'Cement'),
      const Category(id: 'cat-waterproofing', name: 'Water Proofing'),
      const Category(id: 'cat-bricks', name: 'Bricks'),
      const Category(id: 'cat-building-materials', name: 'Building Materials'),
    ];
    expect(
        AppState.sortCategoriesPopular(backendCats)
            .map((Category c) => c.name)
            .toList(),
        <String>[
          'Cement',
          'Bricks',
          'Building Materials',
          'Tiles',
          'Adhesive & Sealants',
          'Water Proofing'
        ]);
    expect(ids, contains('building-materials'));
    expect(ids, contains('waterproofing'));
    expect(ids, contains('tools'));
    // Har category ki photo alag (duplicate nahi)
    final List<String> photos =
        demoCategories.map((Category c) => c.imageUrl).toList();
    expect(photos.toSet().length, photos.length);
  });

  test('cart add aur total sahi kaam karta hai', () {
    final AppState state = AppState();
    final Product cement = state.products.first;
    state.addToCart(cement, 2);
    expect(state.cartCount, 2);
    expect(state.cartSubtotal, cement.price * 2);
    state.setQuantity(cement, 0);
    expect(state.cartCount, 0);
  });

  test('nayi categories, discount aur reorder kaam karte hain', () {
    final AppState state = AppState();
    expect(state.categories.length, greaterThanOrEqualTo(14));
    for (final Category c in state.categories) {
      expect(state.productsOfCategory(c.id), isNotEmpty,
          reason: '${c.name} mein product hona chahiye');
    }
    expect(state.products.first.discountPercent, greaterThan(0));
    final int added = state.reorder(state.orders.first);
    expect(added, greaterThan(0));
    expect(state.cartCount, greaterThan(0));
  });

  test('har category mein subcategories, products aur real images hain', () {
    final AppState state = AppState();
    for (final Category c in state.categories) {
      expect(c.imageUrl, isNotEmpty, reason: '${c.name} image');
      final List<SubCategory> subs = state.subCategoriesOfCategory(c.id);
      expect(subs.length, inInclusiveRange(4, 6),
          reason: '${c.name} subcategories');
      for (final SubCategory sub in subs) {
        expect(sub.imageUrl, isNotEmpty);
        expect(state.productsOfSubCategory(sub.id), isNotEmpty,
            reason: '${sub.name} mein product hona chahiye');
      }
    }
    for (final Product p in state.products) {
      expect(p.imageUrl, isNotEmpty, reason: '${p.name} image');
      expect(
        p.imageUrl.contains('images.pexels.com') ||
            p.imageUrl.contains('images.unsplash.com') ||
            p.imageUrl.contains('wikimedia.org'),
        isTrue,
        reason: '${p.name} image verified stock source se ho',
      );
      expect(p.subcategoryId, isNotEmpty);
    }
    expect(demoSubCategories.length, greaterThanOrEqualTo(72));
  });

  testWidgets('ADD stepper, bulk << >> aur View Cart pill kaam karte hain',
      (WidgetTester tester) async {
    final AppState state = AppState();
    final Product product =
        state.products.firstWhere((Product p) => !p.hasVariants);
    await tester.pumpWidget(
      MaterialApp(
        home: AnimatedBuilder(
          animation: state,
          builder: (BuildContext context, Widget? _) {
            return Scaffold(
              bottomNavigationBar: FloatingCartBar(
                itemCount: state.cartCount,
                total: state.cartSubtotal,
                items: state.cartItems,
                onTap: () {},
              ),
              body: ProductCard(
                product: product,
                quantity: state.quantityOf(product.id),
                onTap: () {},
                onQuantityChanged: (int q) => state.setQuantity(product, q),
              ),
            );
          },
        ),
      ),
    );
    expect(find.text('ADD'), findsOneWidget);
    expect(find.text('View Cart'), findsNothing);
    await tester.tap(find.text('ADD'));
    await tester.pump();
    expect(state.quantityOf(product.id), 1);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('View Cart'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(state.quantityOf(product.id), 2);
    // Bulk >> se 10 badhe, << se 10 ghate
    await tester.tap(find.byIcon(Icons.keyboard_double_arrow_right));
    await tester.pump();
    expect(state.quantityOf(product.id), 12);
    await tester.tap(find.byIcon(Icons.keyboard_double_arrow_left));
    await tester.pump();
    expect(state.quantityOf(product.id), 2);
    expect(find.textContaining('units'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(state.quantityOf(product.id), 0);
    expect(find.text('ADD'), findsOneWidget);
    expect(find.text('View Cart'), findsNothing);
  });

  testWidgets('category screen mein rail se subcategory filter hota hai',
      (WidgetTester tester) async {
    final AppState state = AppState();
    final Category cement = state.categories.first;
    await tester.pumpWidget(
      MaterialApp(home: CategoryDetailScreen(state: state, category: cement)),
    );
    await tester.pump();
    // PDF design: pehle sirf search icon, tap karne par search bar khulta hai
    expect(find.text('Select product to add'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.search));
    await tester.pump();
    expect(find.text('Cement search karo...'), findsOneWidget);
    expect(find.byIcon(Icons.tune), findsOneWidget);
    expect(find.text('OPC Cement'), findsWidgets);
    expect(find.text('Premium Cement'), findsOneWidget);
    await tester.ensureVisible(find.text('Wall Putty').first);
    await tester.pump();
    await tester.tap(find.text('Wall Putty').first);
    await tester.pump();
    expect(find.text('Premium Cement'), findsNothing);
    expect(find.textContaining('Wall Putty'), findsWidgets);
  });

  test('variants: 15+ products par options, variant cart line alag banti hai',
      () {
    final AppState state = AppState();
    final List<Product> withVariants =
        state.products.where((Product p) => p.hasVariants).toList();
    expect(withVariants.length, greaterThanOrEqualTo(15));
    final Product cement = withVariants.first;
    state.addToCart(cement, 2, cement.variants.first);
    state.addToCart(cement, 1, cement.variants.last);
    expect(state.cartItems.length, 2);
    expect(state.quantityOf(cement.id), 3);
    expect(state.cartSubtotal,
        cement.variants.first.price * 2 + cement.variants.last.price);
    expect(state.cartItems.first.variantLabel, isNotEmpty);
  });

  test('store hours: 8 AM - 10 PM open, baaki band', () {
    expect(isStoreOpen(DateTime(2026, 12, 25, 9)), isTrue);
    expect(isStoreOpen(DateTime(2026, 12, 25, 21, 59)), isTrue);
    expect(isStoreOpen(DateTime(2026, 12, 25, 7, 59)), isFalse);
    expect(isStoreOpen(DateTime(2026, 12, 25, 22)), isFalse);
    expect(storeClosedMessage(DateTime(2026, 12, 25, 6)), contains('8:00 AM'));
  });

  testWidgets('variant ADD par sheet khulti hai, chunne par cart mein jata hai',
      (WidgetTester tester) async {
    final AppState state = AppState();
    final Product product =
        state.products.firstWhere((Product p) => p.hasVariants);
    await tester.pumpWidget(
      MaterialApp(
        home: AnimatedBuilder(
          animation: state,
          builder: (BuildContext context, Widget? _) {
            return Scaffold(
              body: Center(
                child: SizedBox(
                  width: 220,
                  child: ProductCard(
                    product: product,
                    quantity: state.quantityOf(product.id),
                    onTap: () {},
                    onQuantityChanged: (int q) => state.setQuantity(product, q),
                    onVariantSelected: (ProductVariant v) =>
                        state.addToCart(product, 1, v),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    expect(find.text('${product.variants.length} options'), findsOneWidget);
    await tester.tap(find.text('ADD'));
    await tester.pumpAndSettle();
    expect(find.text('Pack size choose karo'), findsOneWidget);
    await tester.tap(find.text(product.variants.last.label));
    await tester.pumpAndSettle();
    expect(state.quantityOf(product.id), 1);
    expect(state.cartItems.single.variant?.id, product.variants.last.id);
  });

  testWidgets('home header: Deliver to, availability pill, Popular Categories',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final AppState state = AppState();
    await tester.pumpWidget(
        MaterialApp(home: HomeScreen(state: state, onOpenCategories: () {})));
    await tester.pump();
    expect(find.text('Deliver to'), findsOneWidget);
    expect(find.text(state.site), findsWidgets);
    // Pill par store timing ka ek hi sach dikhta hai
    expect(find.text(isStoreOpen() ? '30 min delivery' : storeOpensLabel()),
        findsWidgets);
    expect(find.byIcon(Icons.mic_none), findsOneWidget);
    for (int i = 0;
        i < 6 && find.text('Popular Categories').evaluate().isEmpty;
        i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pump();
    }
    expect(find.text('Popular Categories'), findsOneWidget);
  });

  testWidgets('bottom nav: Home, Category, Help, Profile aur Help screen',
      (WidgetTester tester) async {
    final AppState state = AppState();
    await tester.pumpWidget(MaterialApp(home: MainShell(state: state)));
    await tester.pump();
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Category'), findsOneWidget);
    expect(find.text('Help'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    await tester.tap(find.text('Help'));
    await tester.pump();
    expect(find.text('Call karo'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pump();
    expect(find.textContaining('minimum quantity'), findsWidgets);
  });

  testWidgets('category screen: Select product to add aur Suggest card',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final AppState state = AppState();
    await tester.pumpWidget(MaterialApp(
        home: CategoryDetailScreen(
            state: state, category: state.categories.first)));
    await tester.pump();
    expect(find.text('Select product to add'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -1600));
    await tester.pump();
    expect(find.text('Suggest a product'), findsOneWidget);
  });

  testWidgets('track order: map, Arriving pill, partner, items, price',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final AppState state = AppState();
    final Product p = state.products.first;
    final OrderModel order = OrderModel(
      id: 'SPZ-9999',
      title: p.name,
      total: 720,
      status: 'OUT_FOR_DELIVERY',
      address: 'Lal Bazar',
      dateLabel: 'Today',
      itemTypes: 1,
      items: <CartItem>[
        CartItem(product: p, quantity: 2, variant: p.variants.last)
      ],
    );
    await tester.pumpWidget(
        MaterialApp(home: TrackOrderScreen(state: state, order: order)));
    await tester.pump();
    expect(find.textContaining('Arriving in'), findsOneWidget);
    expect(find.textContaining('Delivery Partner'), findsOneWidget);
    expect(find.byIcon(Icons.local_shipping), findsWidgets);
    expect(find.byIcon(Icons.home), findsWidgets);
    await tester.pump(const Duration(seconds: 3));
    expect(find.textContaining('Arriving in'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -1600));
    await tester.pump();
    expect(find.text('Instant Delivery'), findsOneWidget);
    expect(find.text(p.variants.last.label), findsWidgets);
    // Tracking screen band karo: 5-sec polling timer bhi band ho.
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('checkout payment modes: COD, UPI, Card, Bank Transfer',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final AppState state = AppState();
    state.addToCart(state.products.first, 1);
    await tester.pumpWidget(MaterialApp(home: CheckoutScreen(state: state)));
    await tester.pump();
    await tester.drag(find.byType(ListView).first, const Offset(0, -1800));
    await tester.pump();
    expect(find.text('Cash on Delivery (COD)'), findsOneWidget);
    expect(find.text('UPI'), findsOneWidget);
    expect(find.text('Card'), findsOneWidget);
    expect(find.text('Bank Transfer'), findsOneWidget);
    expect(find.textContaining('secure'), findsOneWidget);
    expect(find.textContaining('Proceed to Pay'), findsOneWidget);
  });

  testWidgets('single store: home par Nearby Suppliers nahi, Splyzo Store hai',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final AppState state = AppState();
    await tester.pumpWidget(
        MaterialApp(home: HomeScreen(state: state, onOpenCategories: () {})));
    await tester.pump();
    for (int i = 0;
        i < 6 && find.text('Splyzo Store').evaluate().isEmpty;
        i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pump();
    }
    expect(find.text('Splyzo Store'), findsWidgets);
    expect(find.text('Nearby Suppliers'), findsNothing);
    expect(find.text('Sharma Traders'), findsNothing);
    expect(find.text('Gupta Hardware'), findsNothing);
  });

  testWidgets('product card/detail par dukaan naam nahi, Sold by Splyzo hai',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final AppState state = AppState();
    final Product p = state.products.first;
    await tester.pumpWidget(
        MaterialApp(home: ProductDetailScreen(state: state, product: p)));
    await tester.pump();
    expect(find.text('Sold by Splyzo'), findsOneWidget);
    expect(find.textContaining('Sold by Sharma'), findsNothing);
    expect(find.textContaining(p.supplierName), findsNothing);
    expect(find.text('Call karo'), findsNothing);
    expect(find.text('Directions'), findsNothing);
  });

  testWidgets('cart ek hi list: Splyzo Store header, supplier grouping nahi',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final AppState state = AppState();
    // Alag-alag andar ke supplier wale products bhi ek list mein
    state.addToCart(state.products.first, 1);
    state.addToCart(state.products[3], 1);
    await tester.pumpWidget(
        MaterialApp(home: CartScreen(state: state, onContinueShopping: () {})));
    await tester.pump();
    expect(find.text('Splyzo Store'), findsOneWidget);
    expect(find.text('Sharma Traders'), findsNothing);
    expect(find.text('Gupta Hardware'), findsNothing);
    expect(find.text('Price Details'), findsOneWidget);
  });

  test('location: haversine distance sahi calculate hoti hai', () {
    // Ek hi jagah = 0 km
    expect(haversineKm(28.61, 77.20, 28.61, 77.20), closeTo(0, 0.001));
    // Delhi se ~1 degree uttar ~111 km
    expect(haversineKm(28.61, 77.20, 29.61, 77.20), closeTo(111.2, 1.5));
    // Chhoti doori: 0.01 degree lat ~1.11 km
    expect(haversineKm(28.61, 77.20, 28.62, 77.20), closeTo(1.11, 0.05));
  });

  test('location milne par delivery area set hota hai', () {
    final AppState state = AppState();
    state.applyUserLocation(28.6139, 77.2090, 'Connaught Place, Delhi');
    expect(state.hasUserLocation, isTrue);
    expect(state.site, 'Connaught Place, Delhi');
    expect(state.locationStatus, LocationStatus.granted);
    // Suppliers distance ke badhte order mein
    for (int i = 1; i < state.suppliers.length; i++) {
      expect(state.suppliers[i].distanceKm,
          greaterThanOrEqualTo(state.suppliers[i - 1].distanceKm));
    }
    // Har supplier ke paas coordinates aur asli distance hai
    for (final Supplier sup in state.suppliers) {
      expect(sup.latitude, isNotNull);
      expect(sup.longitude, isNotNull);
      expect(
          sup.distanceKm,
          closeTo(haversineKm(28.6139, 77.2090, sup.latitude!, sup.longitude!),
              0.02));
    }
    // Items: sabse paas wale supplier ka product sabse pehle,
    // aur product par supplier distance update ho gayi
    final String nearestId = state.suppliers.first.id;
    expect(state.products.first.supplierId, nearestId);
    expect(state.products.first.supplierDistanceKm,
        state.suppliers.first.distanceKm);
    double last = -1;
    for (final Product p in state.products) {
      expect(p.supplierDistanceKm, greaterThanOrEqualTo(last));
      last = p.supplierDistanceKm;
    }
  });

  test('permission deny par app demo location par chalti rehti hai', () {
    final AppState state = AppState();
    state.setLocationStatus(LocationStatus.denied);
    expect(state.hasUserLocation, isFalse);
    expect(state.site, 'Lal Bazar');
    expect(state.suppliers, isNotEmpty);
    expect(state.products, isNotEmpty);
    // Deny ke baad bhi cart/order flow band nahi hota
    state.addToCart(state.products.first, 1);
    expect(state.cartCount, 1);
  });

  testWidgets('location permission sheet aur deny banner dikhta hai',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final AppState state = AppState();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (BuildContext context) => ElevatedButton(
            onPressed: () => showLocationPermissionSheet(context, state),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.textContaining('location allow karo'), findsOneWidget);
    expect(find.text('Location Allow Karo'), findsOneWidget);
    expect(find.text('Baad mein'), findsOneWidget);
    await tester.tap(find.text('Baad mein'));
    await tester.pumpAndSettle();
    expect(state.locationStatus, LocationStatus.denied);
    // Deny ke baad home banner se dobara on kar sakte hain
    await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: LocationBanner(state: state))));
    await tester.pump();
    expect(find.text('Location on karo'), findsOneWidget);
  });

  testWidgets('category tab: popular order, Water Proofing poora naam',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final AppState state = AppState();
    await tester.pumpWidget(MaterialApp(home: CategoriesScreen(state: state)));
    await tester.pump();
    // Pehli row mein Cement sabse pehle, Adhesive nahi
    final Offset cementPos = tester.getTopLeft(find.text('Cement').first);
    final Offset bricksPos = tester.getTopLeft(find.text('Bricks').first);
    expect(cementPos.dx, lessThan(bricksPos.dx));
    expect(find.text('Building Materials'), findsOneWidget);
    for (int i = 0;
        i < 8 && find.text('Water Proofing').evaluate().isEmpty;
        i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pump();
    }
    expect(find.text('Water Proofing'), findsOneWidget);
  });

  test('paint subcategory aur product photos duplicate nahi', () {
    final List<SubCategory> paintSubs = subCategoriesOf('paint');
    final List<String> photos =
        paintSubs.map((SubCategory s) => s.imageUrl).toList();
    expect(photos.toSet().length, photos.length,
        reason: 'Paint rail ki har subcategory ki alag photo');
    final AppState state = AppState();
    final List<Product> paintProducts = state.productsOfCategory('paint');
    final List<String> pPhotos =
        paintProducts.map((Product p) => p.imageUrl).toList();
    expect(pPhotos.toSet().length, greaterThanOrEqualTo(4),
        reason: 'Paint products mein kam se kam 4 alag photos');
  });

  test('quantity sync: display variant aur total hamesha match', () {
    final AppState state = AppState();
    final Product cement =
        state.products.firstWhere((Product p) => p.id == 'p1');
    final ProductVariant small = cement.variants.first; // 25 kg, 195
    final ProductVariant big = cement.variants.last; // 50 kg, 360
    // Card par default pack wahi jiska price card par hai (50 kg, 360)
    expect(state.displayVariant(cement)?.id, big.id);
    expect(state.displayQuantity(cement), 0);
    // Sheet se 25 kg chuna to card par wahi pack/price dikhega
    state.addToCart(cement, 2, small);
    expect(state.displayVariant(cement)?.id, small.id);
    expect(state.displayQuantity(cement), 2);
    expect(state.cartSubtotal, 390);
    expect(state.displayVariant(cement)!.price * state.displayQuantity(cement),
        state.cartSubtotal);
    // Dusra pack bhi cart mein ho to alag track, note ke liye count
    state.addToCart(cement, 1, big);
    expect(state.quantityOfVariant(cement.id, small), 2);
    expect(state.quantityOfVariant(cement.id, big), 1);
    expect(state.otherVariantQuantity(cement), 2);
    expect(state.cartSubtotal, 390 + 360);
    // Quantity 0 karne par woh line cart se hat jati hai
    state.setQuantity(cement, 0, big);
    expect(state.quantityOfVariant(cement.id, big), 0);
    expect(state.displayVariant(cement)?.id, small.id);
    expect(state.displayQuantity(cement), 2);
  });

  testWidgets('home se quantity 2, detail par bhi 2; stepper cart update kare',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final AppState state = AppState();
    final Product cement =
        state.products.firstWhere((Product p) => p.id == 'p1');
    await tester.pumpWidget(
      MaterialApp(
        home: AnimatedBuilder(
          animation: state,
          builder: (BuildContext context, Widget? _) {
            return Scaffold(
              body: Center(
                child: SizedBox(
                  width: 260,
                  height: 380,
                  child: ProductCard(
                    product: cement,
                    quantity: state.displayQuantity(cement),
                    selectedVariant: state.displayVariant(cement),
                    quantityForVariant: (ProductVariant v) =>
                        state.quantityOfVariant(cement.id, v),
                    otherVariantQuantity: state.otherVariantQuantity(cement),
                    onTap: () => openProduct(context, state, cement),
                    onQuantityChanged: (int q) => state.setQuantity(
                        cement, q, state.displayVariant(cement)),
                    onVariantSelected: (ProductVariant v) =>
                        state.addToCart(cement, 1, v),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    // Card par default pack ka naam + price
    expect(find.textContaining('50 kg Bag'), findsOneWidget);
    expect(find.text('₹360'), findsOneWidget);
    // ADD -> sheet se 25 kg chuno
    await tester.tap(find.text('ADD'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('25 kg Bag'));
    await tester.pumpAndSettle();
    // Card ab 25 kg pack ka price dikhata hai, quantity 1
    expect(find.textContaining('25 kg Bag'), findsOneWidget);
    expect(find.text('₹195'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    // Home par quantity 2 karo
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);
    expect(state.cartSubtotal, 390);
    // Product detail kholo: quantity 2 hi dikhe, 1 nahi
    await tester.tap(find.text('Premium Cement'));
    await tester.pumpAndSettle();
    expect(find.text('Product Details'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Cart: 2'), findsOneWidget);
    expect(find.textContaining('pehle se'), findsNothing);
    expect(find.textContaining('View Cart • ₹390'), findsOneWidget);
    // Detail stepper se badhao: cart seedha update
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('3'), findsOneWidget);
    expect(state.quantityOfVariant(cement.id, cement.variants.first), 3);
    expect(find.textContaining('View Cart • ₹585'), findsOneWidget);
    // Variant badlo: 50 kg ki quantity 0, Add to Cart button
    await tester.tap(find.text('50 kg Bag'));
    await tester.pump();
    expect(find.textContaining('Add to Cart • ₹360'), findsOneWidget);
    await tester.tap(find.textContaining('Add to Cart • ₹360'));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Cart: 1'), findsOneWidget);
    expect(find.textContaining('View Cart • ₹945'), findsOneWidget);
    // Wapas 25 kg: uski quantity 3 hi hai
    await tester.tap(find.text('25 kg Bag'));
    await tester.pump();
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Cart: 3'), findsOneWidget);
    // Quantity 0 karo to item cart se hat jaye, Add button wapas
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(state.quantityOfVariant(cement.id, cement.variants.first), 0);
    expect(find.textContaining('Add to Cart • ₹195'), findsOneWidget);
  });

  // ---- Expert booking + bulk quote real-time ----
  ServiceBooking backendBooking(String status) =>
      ServiceBooking.fromJson(<String, dynamic>{
        'id': 'svb-701',
        'serviceId': 'svc-plumber',
        'serviceName': 'Plumber',
        'charge': 399,
        'address': 'House 21, Lal Bazar',
        'preferredDate': '28/12/2026',
        'preferredTime': '10 AM - 12 PM',
        'note': 'Tap leakage',
        'status': status,
      }, service: demoServices.first);

  test('booking refresh: status backend se update, demo booking bani rahe',
      () async {
    String status = 'PENDING';
    bool backendDown = false;
    final AppState state = AppState(bookingsFetcher: () async {
      if (backendDown) throw Exception('backend band');
      return <ServiceBooking>[backendBooking(status)];
    });
    // Local demo booking (backend tak nahi gayi)
    state.bookings = <ServiceBooking>[
      ServiceBooking(
        id: 'SVC-5001',
        service: demoServices[1],
        dateLabel: '29/12/2026',
        timeSlot: '8 AM - 10 AM',
        address: 'Lal Bazar',
        note: '',
      ),
    ];
    expect(await state.refreshBookings(), isTrue);
    expect(state.bookings.length, 2);
    expect(state.bookings.first.status, 'PENDING');
    expect(state.bookings.first.statusLabel, 'Pending');
    expect(state.bookings.last.id, 'SVC-5001');

    // Backend par status badla -> agli refresh mein naya status
    status = 'COMPLETED';
    expect(await state.refreshBookings(), isTrue);
    expect(state.bookings.first.statusLabel, 'Completed');
    expect(state.bookings.length, 2);

    // Backend band -> list waise hi, kuch gayab nahi
    backendDown = true;
    expect(await state.refreshBookings(), isFalse);
    expect(state.bookings.length, 2);
    expect(state.bookings.first.status, 'COMPLETED');
    expect(state.bookings.last.id, 'SVC-5001');
  });

  test('quote refresh: price reply aaye to price, backend band to waise hi',
      () async {
    bool responded = false;
    bool backendDown = false;
    final AppState state = AppState(quotesFetcher: () async {
      if (backendDown) throw Exception('backend band');
      return <QuoteRequest>[
        QuoteRequest.fromJson(<String, dynamic>{
          'id': 'quo-501',
          'material': 'Cement',
          'quantity': 200,
          'unit': 'bag',
          'deliveryAddress': 'Lal Bazar site',
          'status': responded ? 'RESPONDED' : 'PENDING',
          'supplierPrice': responded ? 64000 : null,
          'supplierMessage': responded ? 'Delivery free' : null,
        }),
      ];
    });
    state.quotes = <QuoteRequest>[
      const QuoteRequest(
          id: 'local-quote-5001', material: 'Bricks', quantity: 5000),
    ];
    expect(await state.refreshQuotes(), isTrue);
    expect(state.quotes.first.statusLabel, 'Pending');
    expect(state.quotes.first.supplierPrice, isNull);
    expect(state.quotes.last.id, 'local-quote-5001');

    responded = true;
    expect(await state.refreshQuotes(), isTrue);
    expect(state.quotes.first.statusLabel, 'Price aa gaya');
    expect(state.quotes.first.supplierPrice, 64000);
    expect(state.quotes.first.supplierMessage, 'Delivery free');
    expect(state.quotes.length, 2);

    backendDown = true;
    expect(await state.refreshQuotes(), isFalse);
    expect(state.quotes.length, 2);
    expect(state.quotes.first.supplierPrice, 64000);
  });

  testWidgets(
      'expert services 320dp: khulte hi refresh + 10 sec polling se '
      'booking status live badle', (WidgetTester tester) async {
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    String status = 'PENDING';
    int fetchCount = 0;
    final AppState state = AppState(bookingsFetcher: () async {
      fetchCount++;
      return <ServiceBooking>[backendBooking(status)];
    });
    await tester
        .pumpWidget(MaterialApp(home: ExpertServicesScreen(state: state)));
    await tester.pump();
    expect(fetchCount, 1, reason: 'screen khulte hi refresh');
    await tester.scrollUntilVisible(find.text('Pending'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pump();
    expect(find.text('Meri bookings'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Backend par Confirmed hua; 10 sec polling par screen badle
    status = 'CONFIRMED';
    await tester.pump(const Duration(seconds: 10));
    await tester.pump();
    expect(fetchCount, greaterThanOrEqualTo(2));
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Pending'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
      'bulk quote 320dp: Meri quote requests mein polling se '
      'price reply dikhe', (WidgetTester tester) async {
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    bool responded = false;
    final AppState state = AppState(quotesFetcher: () async {
      return <QuoteRequest>[
        QuoteRequest.fromJson(<String, dynamic>{
          'id': 'quo-502',
          'material': 'TMT Steel 12mm',
          'quantity': 2,
          'unit': 'ton',
          'deliveryAddress': 'MG Road',
          'status': responded ? 'RESPONDED' : 'PENDING',
          'supplierPrice': responded ? 64000 : null,
          'supplierMessage':
              responded ? 'Delivery free, 2 din mein site par' : null,
        }),
      ];
    });
    await tester.pumpWidget(MaterialApp(home: BulkQuoteScreen(state: state)));
    await tester.pump();
    expect(find.text('Meri quote requests'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Pending'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pump();
    expect(find.text('Pending'), findsOneWidget);
    expect(find.textContaining('Price:'), findsNothing);
    expect(tester.takeException(), isNull);

    responded = true;
    await tester.pump(const Duration(seconds: 10));
    await tester.pump();
    expect(find.text('Price aa gaya'), findsOneWidget);
    expect(find.text('Price: ₹64,000'), findsOneWidget);
    expect(find.textContaining('Delivery free'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('booking confirm 320dp: live status note + status update',
      (WidgetTester tester) async {
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    String status = 'PENDING';
    final AppState state = AppState(bookingsFetcher: () async {
      return <ServiceBooking>[backendBooking(status)];
    });
    state.bookings = <ServiceBooking>[backendBooking('PENDING')];
    await tester.pumpWidget(MaterialApp(
      home: BookingConfirmedScreen(state: state, booking: state.bookings.first),
    ));
    await tester.pump();
    expect(find.text('Pending'), findsOneWidget);
    await tester.scrollUntilVisible(
        find.textContaining('live update hoga'), 200);
    await tester.pump();
    expect(find.textContaining('live update hoga'), findsOneWidget);
    expect(tester.takeException(), isNull);

    status = 'CONFIRMED';
    await tester.pump(const Duration(seconds: 10));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('Confirmed'), -200);
    await tester.pump();
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Pending'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
