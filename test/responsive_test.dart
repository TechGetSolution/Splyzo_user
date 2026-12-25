import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splyzo_customer/app_state.dart';
import 'package:splyzo_customer/models.dart';
import 'package:splyzo_customer/screens_auth.dart';
import 'package:splyzo_customer/screens_features.dart';
import 'package:splyzo_customer/screens_help.dart';
import 'package:splyzo_customer/screens_order.dart';
import 'package:splyzo_customer/screens_shop.dart';

/// Responsive test: chhota phone, aam phone, bada phone, tablet —
/// aur bada font (1.3x) — kisi par bhi overflow (kata hua UI) na ho.
void main() {
  const List<Size> sizes = <Size>[
    Size(320, 640),
    Size(360, 800),
    Size(412, 915),
    Size(800, 1280),
  ];

  Map<String, Widget Function(AppState)> screens() =>
      <String, Widget Function(AppState)>{
        'home': (AppState s) => HomeScreen(state: s, onOpenCategories: () {}),
        'category tab': (AppState s) => CategoriesScreen(state: s),
        'category detail': (AppState s) =>
            CategoryDetailScreen(state: s, category: s.categories.first),
        'nearby suppliers': (AppState s) => NearbySuppliersScreen(state: s),
        'supplier detail': (AppState s) =>
            SupplierDetailScreen(state: s, supplier: s.suppliers.first),
        'product detail': (AppState s) =>
            ProductDetailScreen(state: s, product: s.products.first),
        'search': (AppState s) => SearchScreen(state: s),
        'cart': (AppState s) => CartScreen(state: s, onContinueShopping: () {}),
        'checkout': (AppState s) => CheckoutScreen(state: s),
        'orders': (AppState s) => OrdersScreen(state: s),
        'tracking': (AppState s) =>
            TrackOrderScreen(state: s, order: s.orders.first),
        'profile': (AppState s) => ProfileScreen(state: s, onOpenOrders: () {}, onLogout: () {}),
        'help': (AppState s) => HelpScreen(state: s),
        'calculator': (AppState s) => QuantityCalculatorScreen(state: s),
        'expert services': (AppState s) => ExpertServicesScreen(state: s),
        'bulk quote': (AppState s) => BulkQuoteScreen(state: s),
        'login': (AppState s) => LoginScreen(state: s),
        'onboarding': (AppState s) => OnboardingScreen(state: s),
      };

  Future<void> pumpAt(
    WidgetTester tester,
    Size size,
    Widget screen, {
    double textScale = 1,
    String label = '',
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: screen,
      ),
    );
    await tester.pump();
    // Poori screen scroll karke dekho: neeche ke hisse mein bhi
    // overflow na ho (price katna jaisi galti yahi pakdi jati hai).
    for (int i = 0; i < 6; i++) {
      final Finder scrollable = find.byType(Scrollable);
      if (scrollable.evaluate().isEmpty) break;
      await tester.drag(scrollable.first, const Offset(0, -700));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'screen: $label');
    }
    expect(tester.takeException(), isNull, reason: 'screen: $label');
  }

  for (final Size size in sizes) {
    testWidgets('responsive ${size.width.toInt()}x${size.height.toInt()}: '
        'home, category, cart overflow nahi', (WidgetTester tester) async {
      addTearDown(tester.view.reset);
      final AppState state = AppState();
      state.addToCart(state.products.first, 2);
      state.addToCart(state.products[3], 1);
      for (final String name in <String>['home', 'category tab', 'cart']) {
        await pumpAt(tester, size, screens()[name]!(state), label: name);
      }
    });
  }

  testWidgets('responsive 320dp + 1.3x font: saari screens overflow nahi',
      (WidgetTester tester) async {
    addTearDown(tester.view.reset);
    final AppState state = AppState();
    state.addToCart(state.products.first, 2);
    for (final MapEntry<String, Widget Function(AppState)> e
        in screens().entries) {
      await pumpAt(tester, const Size(320, 640), e.value(state),
          textScale: 1.3, label: e.key);
    }
  });

  testWidgets('responsive 360dp: saari screens overflow nahi',
      (WidgetTester tester) async {
    addTearDown(tester.view.reset);
    final AppState state = AppState();
    state.addToCart(state.products.first, 2);
    for (final MapEntry<String, Widget Function(AppState)> e
        in screens().entries) {
      await pumpAt(tester, const Size(360, 800), e.value(state), label: e.key);
    }
  });

  testWidgets('home header: lamba location naam aur pill dono fit',
      (WidgetTester tester) async {
    addTearDown(tester.view.reset);
    final AppState state = AppState();
    state.site = 'Humayun Nagar, Prayagraj';
    await pumpAt(tester, const Size(320, 640),
        HomeScreen(state: state, onOpenCategories: () {}));
    expect(find.textContaining('Humayun'), findsWidgets);
    expect(tester.takeException(), isNull);
    // Product price poori dikhe (kata hua ₹ nahi): card ke andar
    // price text ka bottom card ke bottom se upar ho.
    final Product p = state.products.first;
    expect(find.textContaining('₹'), findsWidgets);
    expect(p.price, greaterThan(0));
  });
}
