import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/theme/app_colors.dart';

/// 5-item bottom navigation shell matching the Tournament Nepal UI reference:
/// 1. Home  2. Contests  3. Create (elevated center +)  4. Wallet  5. Profile
class MainShell extends StatelessWidget {
  final Widget child;
  final int currentIndex;

  const MainShell({
    super.key,
    required this.child,
    required this.currentIndex,
  });

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/home');
      case 1:
        context.go('/contests');
      case 2:
        context.go('/create');
      case 3:
        context.go('/wallet');
      case 4:
        context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 66,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: LucideIcons.home,
                  label: 'Home',
                  selected: currentIndex == 0,
                  onTap: () => _onTap(context, 0),
                ),
                _NavItem(
                  icon: LucideIcons.trophy,
                  label: 'Contests',
                  selected: currentIndex == 1,
                  onTap: () => _onTap(context, 1),
                ),
                // Center elevated Create button
                GestureDetector(
                  onTap: () => _onTap(context, 2),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: currentIndex == 2
                              ? AppColors.primaryRedGradient
                              : AppColors.goldGradient,
                          boxShadow: [
                            BoxShadow(
                              color: (currentIndex == 2
                                      ? AppColors.neonRed
                                      : AppColors.gold)
                                  .withOpacity(0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(
                          LucideIcons.plus,
                          color: currentIndex == 2 ? Colors.white : Colors.black,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Create',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: currentIndex == 2 ? FontWeight.w700 : FontWeight.w500,
                          color: currentIndex == 2
                              ? AppColors.neonRed
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _NavItem(
                  icon: LucideIcons.wallet,
                  label: 'Wallet',
                  selected: currentIndex == 3,
                  onTap: () => _onTap(context, 3),
                ),
                _NavItem(
                  icon: LucideIcons.user,
                  label: 'Profile',
                  selected: currentIndex == 4,
                  onTap: () => _onTap(context, 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.gold : AppColors.textMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
