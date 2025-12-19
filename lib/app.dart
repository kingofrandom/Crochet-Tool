import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:crochet_tool/presentation/screens/home_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      title: 'Crochet Tool App',
      // theme: AppTheme.lightTheme, // Theme is applied in main.dart
    );
  }
}

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
  ],
);

