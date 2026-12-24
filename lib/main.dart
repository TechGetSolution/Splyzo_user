import 'package:flutter/material.dart';

import 'app_state.dart';
import 'screens_auth.dart';
import 'theme.dart';

void main() {
  runApp(const SplyzoCustomerApp());
}

class SplyzoCustomerApp extends StatefulWidget {
  const SplyzoCustomerApp({super.key});

  @override
  State<SplyzoCustomerApp> createState() => _SplyzoCustomerAppState();
}

class _SplyzoCustomerAppState extends State<SplyzoCustomerApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Splyzo',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: SplashScreen(state: _state),
    );
  }
}
