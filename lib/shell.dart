import 'package:flutter/material.dart';

import 'app_state.dart';
import 'location_service.dart';
import 'screens_auth.dart';
import 'screens_help.dart';
import 'screens_order.dart';
import 'screens_shop.dart';
import 'theme.dart';

/// Bottom navigation shell: Home / Category / Help / Profile.
/// Cart floating View Cart pill se aur Orders home/profile se khulta hai.
/// Tablet par NavigationRail use hota hai (responsive).
class MainShell extends StatefulWidget {
  final AppState state;
  const MainShell({super.key, required this.state});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // Home page khulte hi location flow: permission mili ho to current
    // location fetch karke nearby suppliers/items sort karo; na mili ho
    // to pehle samjhane wali sheet dikhao.
    WidgetsBinding.instance.addPostFrameCallback((_) => _locationFlow());
  }

  Future<void> _locationFlow() async {
    final AppState state = widget.state;
    if (state.hasUserLocation || state.locationPromptShown) return;
    final LocationStatus status =
        await state.locationService.checkPermission();
    if (!mounted) return;
    switch (status) {
      case LocationStatus.granted:
        final LocationResult r =
            await state.locationService.fetchCurrent();
        if (!mounted) return;
        if (r.status == LocationStatus.granted && r.location != null) {
          state.applyUserLocation(r.location!.latitude,
              r.location!.longitude, r.location!.label);
        } else {
          state.setLocationStatus(r.status);
        }
        break;
      case LocationStatus.denied:
        await showLocationPermissionSheet(context, state);
        break;
      case LocationStatus.serviceOff:
      case LocationStatus.deniedForever:
        // Banner dikhega, wahan se settings khul sakti hai.
        state.setLocationStatus(status);
        break;
      default:
        state.setLocationStatus(status);
    }
  }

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
      HelpScreen(state: state),
      ProfileScreen(
        state: state,
        onOpenOrders: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => OrdersScreen(state: state)),
        ),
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
                      destinations: const <NavigationRailDestination>[
                        NavigationRailDestination(
                          icon: Icon(Icons.home_outlined),
                          selectedIcon: Icon(Icons.home),
                          label: Text('Home'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.grid_view_outlined),
                          selectedIcon: Icon(Icons.grid_view),
                          label: Text('Category'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.support_agent_outlined),
                          selectedIcon: Icon(Icons.support_agent),
                          label: Text('Help'),
                        ),
                        NavigationRailDestination(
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
                destinations: const <NavigationDestination>[
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home, color: AppColors.orange),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.grid_view_outlined),
                    selectedIcon:
                        Icon(Icons.grid_view, color: AppColors.orange),
                    label: 'Category',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.support_agent_outlined),
                    selectedIcon:
                        Icon(Icons.support_agent, color: AppColors.orange),
                    label: 'Help',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person, color: AppColors.orange),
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
