import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zpendr/core/theme/app_theme.dart';

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.path,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String path;
}

const List<_NavItem> _Destinations = [
  _NavItem(
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_filled,
    label: 'Home',
    path: '/home',
  ),
  _NavItem(
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long_rounded,
    label: 'Transactions',
    path: '/transactions',
  ),
  _NavItem(
    icon: Icons.flag_outlined,
    selectedIcon: Icons.flag_rounded,
    label: 'Goals',
    path: '/goals',
  ),
  _NavItem(
    icon: Icons.auto_graph_outlined,
    selectedIcon: Icons.auto_graph,
    label: 'Insights',
    path: '/insights',
  ),
];

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();

    int selectedIndex = _Destinations.indexWhere(
      (d) => location.startsWith(d.path),
    );
    if (selectedIndex < 0) selectedIndex = 0;

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        alignment: Alignment.bottomCenter,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.ofSurface(context),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: AppColors.ofBorder(context), width: 1),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.black.withOpacity(0.5)
                    : Colors.black.withOpacity(0.1),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(_Destinations.length, (index) {
              final item = _Destinations[index];
              final isActive = selectedIndex == index;

              return GestureDetector(
                onTap: () => context.go(item.path),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: EdgeInsets.symmetric(
                    horizontal: isActive ? 18 : 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.ofPrimary(context).withOpacity(0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isActive ? item.selectedIcon : item.icon,
                        size: 22,
                        color: isActive
                            ? AppColors.ofTextPrimary(context)
                            : AppColors.ofTextSecondary(
                                context,
                              ).withOpacity(0.5),
                      ),
                      if (isActive) ...[
                        const SizedBox(width: 8),
                        Text(
                          item.label,
                          style: TextStyle(
                            color: AppColors.ofTextPrimary(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
