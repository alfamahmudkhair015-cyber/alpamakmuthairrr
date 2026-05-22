import 'package:flutter/material.dart';
import '../utils/colors.dart';

class FloatingBottomNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const FloatingBottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

class FloatingBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<FloatingBottomNavItem>? items;

  const FloatingBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.items,
  });

  @override
  Widget build(BuildContext context) {
    final navItems = items ??
        [
          const FloatingBottomNavItem(
              icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
          const FloatingBottomNavItem(
              icon: Icons.search_outlined,
              activeIcon: Icons.search,
              label: 'Explore'),
          const FloatingBottomNavItem(
              icon: Icons.favorite_border,
              activeIcon: Icons.favorite,
              label: 'Wishlist'),
          const FloatingBottomNavItem(
              icon: Icons.bookmark_outline,
              activeIcon: Icons.bookmark,
              label: 'Booking'),
          const FloatingBottomNavItem(
              icon: Icons.person_outline,
              activeIcon: Icons.person,
              label: 'Profile'),
        ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(34),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(navItems.length, (index) {
              final item = navItems[index];
              final selected = index == currentIndex;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(index),
                  behavior: HitTestBehavior.translucent,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    decoration: selected
                        ? BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF7B61FF),
                                Color(0xFF5B8CFF),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(24),
                          )
                        : null,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          selected ? item.activeIcon : item.icon,
                          color: selected ? AppColors.white : AppColors.grey,
                          size: 22,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: selected ? AppColors.white : AppColors.grey,
                          ),
                        ),
                      ],
                    ),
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
