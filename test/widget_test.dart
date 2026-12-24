import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splyzo_customer/app_state.dart';
import 'package:splyzo_customer/demo_data.dart';
import 'package:splyzo_customer/models.dart';
import 'package:splyzo_customer/screens_shop.dart';
import 'package:splyzo_customer/widgets.dart';

void main() {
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
            p.imageUrl.contains('images.unsplash.com'),
        isTrue,
        reason: '${p.name} image sirf Pexels/Unsplash se ho',
      );
      expect(p.subcategoryId, isNotEmpty);
    }
    expect(demoSubCategories.length, greaterThanOrEqualTo(72));
  });

  testWidgets('ADD TO CART stepper aur floating cart bar kaam karte hain',
      (WidgetTester tester) async {
    final AppState state = AppState();
    final Product product = state.products.first;
    await tester.pumpWidget(
      MaterialApp(
        home: AnimatedBuilder(
          animation: state,
          builder: (BuildContext context, Widget? _) {
            return Scaffold(
              bottomNavigationBar: FloatingCartBar(
                itemCount: state.cartCount,
                total: state.cartSubtotal,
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
    expect(find.text('ADD TO CART'), findsOneWidget);
    expect(find.text('View Cart'), findsNothing);
    await tester.tap(find.text('ADD TO CART'));
    await tester.pump();
    expect(state.quantityOf(product.id), 1);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('View Cart'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(state.quantityOf(product.id), 2);
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(state.quantityOf(product.id), 0);
    expect(find.text('ADD TO CART'), findsOneWidget);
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
}
