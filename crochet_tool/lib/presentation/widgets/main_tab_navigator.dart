import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/screens/home_screen.dart';
import 'package:crochet_tool/presentation/screens/more_screen.dart';
import 'package:crochet_tool/presentation/screens/patterns_library_screen.dart';
import 'package:crochet_tool/presentation/screens/stash_list_screen.dart';

/// Main tab navigator widget that provides bottom navigation bar
/// for the core beta tabs: Projects, Patterns, Add, Stash, and More.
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
    _currentIndex = _navIndexToScreenIndex(widget.initialIndex);
  }

  final List<Widget> _screens = [
    const HomeScreen(),
    const PatternsLibraryScreen(),
    const StashListScreen(),
    const MoreScreen(),
  ];

  void _onTabTapped(int index) {
    if (index == 2) {
      _showAddActionSheet(context);
      return;
    }

    setState(() {
      _currentIndex = _navIndexToScreenIndex(index);
    });
  }

  void _showAddActionSheet(BuildContext context) {
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.9;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: BoxConstraints(maxHeight: maxSheetHeight),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingLG,
              0,
              AppTheme.spacingLG,
              AppTheme.spacingLG,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add to My Stitch Addiction',
                  style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: AppTheme.spacingSM),
                Text(
                  'Capture the next thing you need for a beta making loop.',
                  style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
                const SizedBox(height: AppTheme.spacingMD),
                _AddChoiceTile(
                  icon: Icons.work_outline,
                  title: 'New project',
                  subtitle: 'Start a WIP with just a title',
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    context.push('/projects/add');
                  },
                ),
                _AddChoiceTile(
                  icon: Icons.inventory_2_outlined,
                  title: 'Add yarn',
                  subtitle: 'Log a skein into stash',
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    context.push('/stash/add');
                  },
                ),
                _AddChoiceTile(
                  icon: Icons.pattern_outlined,
                  title: 'Add pattern',
                  subtitle: 'Save a manual pattern entry',
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    context.push('/patterns/add');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  int _navIndexToScreenIndex(int navIndex) {
    if (navIndex <= 1) return navIndex;
    if (navIndex == 3) return 2;
    if (navIndex >= 4) return 3;
    return 0;
  }

  int get _selectedNavIndex {
    if (_currentIndex <= 1) return _currentIndex;
    return _currentIndex + 1;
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
              color: AppTheme.primary.withValues(alpha: 0.08),
              offset: const Offset(0, -4),
              blurRadius: 12,
              spreadRadius: 0,
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedNavIndex,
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
              label: 'Projects',
            ),
            BottomNavigationBarItem(
              icon: _TabIcon(
                icon: Icons.pattern_outlined,
                activeIcon: Icons.pattern,
                isActive: _currentIndex == 1,
              ),
              label: 'Patterns',
            ),
            const BottomNavigationBarItem(
              icon: _TabIcon(
                icon: Icons.add_circle_outline,
                activeIcon: Icons.add_circle,
                isActive: false,
              ),
              label: 'Add',
            ),
            BottomNavigationBarItem(
              icon: _TabIcon(
                icon: Icons.inventory_2_outlined,
                activeIcon: Icons.inventory_2,
                isActive: _currentIndex == 2,
              ),
              label: 'Stash',
            ),
            BottomNavigationBarItem(
              icon: _TabIcon(
                icon: Icons.more_horiz,
                activeIcon: Icons.more,
                isActive: _currentIndex == 3,
              ),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }
}

class _AddChoiceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AddChoiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: AppTheme.surfacePurple,
        foregroundColor: AppTheme.primary,
        child: Icon(icon),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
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
        color: isActive ? AppTheme.surfacePurple : Colors.transparent,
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
