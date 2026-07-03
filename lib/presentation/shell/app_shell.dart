import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_mode_provider.dart';
import '../widgets/svg_icon.dart';

class AppShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idx = navigationShell.currentIndex;
    final mode = ref.watch(appModeProvider);

    return Scaffold(
      body: Column(
        children: [
          // 全域模式切換（幼兒園 ↔ 托嬰中心），所有 tab 共享
          Container(
            color: Colors.white,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 6,
              left: 16,
              right: 16,
              bottom: 8,
            ),
            child: _ModeSegmentedControl(
              mode: mode,
              onChanged: (m) => ref.read(appModeProvider.notifier).state = m,
            ),
          ),
          // 內頁不需再避開狀態列（Segmented Control 已佔據該區域）
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: navigationShell,
            ),
          ),
        ],
      ),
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

class _ModeSegmentedControl extends StatelessWidget {
  final AppMode mode;
  final ValueChanged<AppMode> onChanged;

  const _ModeSegmentedControl({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        children: [
          _segment('幼兒園', AppMode.preschool),
          _segment('托嬰中心', AppMode.childcare),
        ],
      ),
    );
  }

  Widget _segment(String label, AppMode value) {
    final selected = mode == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppTheme.primary : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
