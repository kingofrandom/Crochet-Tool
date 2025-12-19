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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.background,
              AppTheme.backgroundGradientStart,
              AppTheme.backgroundGradientEnd,
            ],
          ),
        ),
        child: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceGlassStrong,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.08),
              offset: const Offset(0, -4),
              blurRadius: 12,
              spreadRadius: 0,
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: AppTheme.textMuted,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedLabelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
          unselectedLabelStyle: Theme.of(context).textTheme.labelLarge,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: [
            BottomNavigationBarItem(
              icon: _TabIcon(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                isActive: _currentIndex == 0,
              ),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: _TabIcon(
                icon: Icons.auto_awesome_outlined,
                activeIcon: Icons.auto_awesome,
                isActive: _currentIndex == 1,
              ),
              label: 'Generate',
            ),
            BottomNavigationBarItem(
              icon: _TabIcon(
                icon: Icons.pattern_outlined,
                activeIcon: Icons.pattern,
                isActive: _currentIndex == 2,
              ),
              label: 'Patterns',
            ),
            BottomNavigationBarItem(
              icon: _TabIcon(
                icon: Icons.shopping_cart_outlined,
                activeIcon: Icons.shopping_cart,
                isActive: _currentIndex == 3,
              ),
              label: 'Shopping',
            ),
            BottomNavigationBarItem(
              icon: _TabIcon(
                icon: Icons.inventory_2_outlined,
                activeIcon: Icons.inventory_2,
                isActive: _currentIndex == 4,
              ),
              label: 'Stash',
            ),
          ],
        ),
      ),
    );
  }
}

class _TabIcon extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final bool isActive;

  const _TabIcon({
    required this.icon,
    required this.activeIcon,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isActive
            ? AppTheme.surfacePurple
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
      ),
      child: Icon(
        isActive ? activeIcon : icon,
        size: isActive ? 24 : 22,
        color: isActive ? AppTheme.primary : AppTheme.textMuted,
      ),
    );
  }
}

