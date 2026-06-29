import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/svg_icon.dart';

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final idx = navigationShell.currentIndex;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppTheme.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: idx,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: const Color(0xFFB8B0A8),
          selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          onTap: (i) => navigationShell.goBranch(i, initialLocation: i == idx),
          items: [
            BottomNavigationBarItem(
              icon: SvgIcon('assets/icons/tab/home.svg', size: 24, color: const Color(0xFFB8B0A8)),
              activeIcon: SvgIcon('assets/icons/tab/home-filled.svg', size: 24, color: AppTheme.primary),
              label: '首頁',
            ),
            BottomNavigationBarItem(
              icon: SvgIcon('assets/icons/tab/map.svg', size: 24, color: const Color(0xFFB8B0A8)),
              activeIcon: SvgIcon('assets/icons/tab/map-filled.svg', size: 24, color: AppTheme.primary),
              label: '地圖',
            ),
            BottomNavigationBarItem(
              icon: SvgIcon('assets/icons/tab/warning.svg', size: 24, color: const Color(0xFFB8B0A8)),
              activeIcon: SvgIcon('assets/icons/tab/warning-filled.svg', size: 24, color: AppTheme.primary),
              label: '裁罰專區',
            ),
          ],
        ),
      ),
    );
  }
}
