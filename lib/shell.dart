import 'package:flutter/material.dart';

import 'app_state.dart';
import 'screens_auth.dart';
import 'screens_order.dart';
import 'screens_shop.dart';
import 'theme.dart';

/// Bottom navigation shell: Home / Categories / Cart / Orders / Profile.
/// Tablet par NavigationRail use hota hai (responsive).
class MainShell extends StatefulWidget {
  final AppState state;
  const MainShell({super.key, required this.state});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(state: widget.state),
      ),
      (Route<dynamic> r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = widget.state;
    final List<Widget> pages = <Widget>[
      HomeScreen(state: state, onOpenCategories: () => _go(1)),
      CategoriesScreen(state: state),
      CartScreen(state: state, onContinueShopping: () => _go(0)),
      OrdersScreen(state: state),
      ProfileScreen(
        state: state,
        onOpenOrders: () => _go(3),
        onLogout: _logout,
      ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool tablet = constraints.maxWidth >= 900;
        final Widget body = IndexedStack(index: _index, children: pages);

        if (tablet) {
          return Scaffold(
            body: Row(
              children: <Widget>[
                AnimatedBuilder(
                  animation: state,
                  builder: (BuildContext context, Widget? _) {
                    return NavigationRail(
                      selectedIndex: _index,
                      onDestinationSelected: _go,
                      labelType: NavigationRailLabelType.all,
                      backgroundColor: Colors.white,
                      selectedIconTheme:
                          const IconThemeData(color: AppColors.orange),
                      selectedLabelTextStyle: const TextStyle(
                        color: AppColors.orange,
                        fontWeight: FontWeight.w800,
                      ),
                      destinations: <NavigationRailDestination>[
                        const NavigationRailDestination(
                          icon: Icon(Icons.home_outlined),
                          selectedIcon: Icon(Icons.home),
                          label: Text('Home'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.grid_view_outlined),
                          selectedIcon: Icon(Icons.grid_view),
                          label: Text('Categories'),
                        ),
                        NavigationRailDestination(
                          icon: Badge(
                            isLabelVisible: state.cartCount > 0,
                            label: Text('${state.cartCount}'),
                            child: const Icon(Icons.shopping_cart_outlined),
                          ),
                          selectedIcon: Badge(
                            isLabelVisible: state.cartCount > 0,
                            label: Text('${state.cartCount}'),
                            child: const Icon(Icons.shopping_cart),
                          ),
                          label: const Text('Cart'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.receipt_long_outlined),
                          selectedIcon: Icon(Icons.receipt_long),
                          label: Text('Orders'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.person_outline),
                          selectedIcon: Icon(Icons.person),
                          label: Text('Profile'),
                        ),
                      ],
                    );
                  },
                ),
                const VerticalDivider(width: 1, color: AppColors.border),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          body: body,
          bottomNavigationBar: AnimatedBuilder(
            animation: state,
            builder: (BuildContext context, Widget? _) {
              return NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: _go,
                backgroundColor: Colors.white,
                indicatorColor: AppColors.lightBlue,
                destinations: <NavigationDestination>[
                  const NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon:
                        Icon(Icons.home, color: AppColors.orange),
                    label: 'Home',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.grid_view_outlined),
                    selectedIcon:
                        Icon(Icons.grid_view, color: AppColors.orange),
                    label: 'Categories',
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: state.cartCount > 0,
                      label: Text('${state.cartCount}'),
                      child: const Icon(Icons.shopping_cart_outlined),
                    ),
                    selectedIcon: Badge(
                      isLabelVisible: state.cartCount > 0,
                      label: Text('${state.cartCount}'),
                      child: const Icon(Icons.shopping_cart,
                          color: AppColors.orange),
                    ),
                    label: 'Cart',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.receipt_long_outlined),
                    selectedIcon: Icon(Icons.receipt_long,
                        color: AppColors.orange),
                    label: 'Orders',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon:
                        Icon(Icons.person, color: AppColors.orange),
                    label: 'Profile',
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
