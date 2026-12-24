import 'package:flutter_test/flutter_test.dart';
import 'package:splyzo_customer/app_state.dart';
import 'package:splyzo_customer/models.dart';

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
}
