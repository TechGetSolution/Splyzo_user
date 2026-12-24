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
}
