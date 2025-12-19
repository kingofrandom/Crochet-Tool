import 'package:flutter/material.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/screens/home_screen.dart';
import 'package:crochet_tool/presentation/screens/pattern_generator_screen.dart';
import 'package:crochet_tool/presentation/screens/patterns_library_screen.dart';
import 'package:crochet_tool/presentation/screens/shopping_list_screen.dart';
import 'package:crochet_tool/presentation/screens/stash_list_screen.dart';

/// Main tab navigator widget that provides bottom navigation bar
/// for the core application tabs: Home, Pattern Generator, Patterns, Shopping, Stash
class MainTabNavigator extends StatefulWidget {
  final int initialIndex;
  const MainTabNavigator({super.key, this.initialIndex = 0});

  @override
  State<MainTabNavigator> createState() => _MainTabNavigatorState();
}

class _MainTabNavigatorState extends State<MainTabNavigator> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  final List<Widget> _screens = [
    const HomeScreen(),
    const PatternGeneratorScreen(),
    const PatternsLibraryScreen(),
    const ShoppingListScreen(),
    const StashListScreen(),
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primarySageGreen,
        unselectedItemColor: AppTheme.textDarkCharcoal.withOpacity(0.6),
        backgroundColor: AppTheme.surfaceWarmCream,
        selectedLabelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
        unselectedLabelStyle: Theme.of(context).textTheme.labelSmall,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_awesome_outlined),
            activeIcon: Icon(Icons.auto_awesome),
            label: 'Generator',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pattern_outlined),
            activeIcon: Icon(Icons.pattern),
            label: 'Patterns',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            activeIcon: Icon(Icons.shopping_cart),
            label: 'Shopping',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2),
            label: 'Stash',
          ),
        ],
      ),
    );
  }
}

