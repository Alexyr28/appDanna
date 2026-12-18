import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';

class NavBarItemData {
  final IconData icon;
  final IconData? selectedIcon;
  final String label;

  const NavBarItemData({
    required this.icon,
    required this.label,
    this.selectedIcon,
  });
}

/// iOS-style tab bar: frosted translucent background with a hairline on top,
/// filled icon + accent color for the selected tab and a tiny pop on select.
/// Meant for a Scaffold with `extendBody: true` so content scrolls under it.
class AnimatedNavBar extends StatelessWidget {
  final List<NavBarItemData> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AnimatedNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.82),
            border: const Border(
              top: BorderSide(color: AppColors.separator, width: 0.5),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 58,
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _NavItem(
                        data: items[i],
                        isSelected: currentIndex == i,
                        onTap: () {
                          if (currentIndex != i) {
                            HapticFeedback.selectionClick();
                            onTap(i);
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final NavBarItemData data;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.data,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.accentBlue : const Color(0xFF8E8E93);
    return Semantics(
      button: true,
      selected: isSelected,
      label: data.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // FittedBox shrinks icon+label on very narrow phones instead of
        // overflowing — no width breakpoint to get wrong.
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSelected ? (data.selectedIcon ?? data.icon) : data.icon,
                    color: color,
                    size: 25,
                  )
                      .animate(target: isSelected ? 1 : 0)
                      .scaleXY(
                        begin: 1,
                        end: 1.1,
                        curve: Curves.easeOutBack,
                        duration: AppMotion.fast,
                      ),
                  const SizedBox(height: 3),
                  AnimatedDefaultTextStyle(
                    duration: AppMotion.fast,
                    curve: AppMotion.curve,
                    style: AppTheme.caption.copyWith(
                      fontSize: 10.5,
                      color: color,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                    child: Text(data.label, maxLines: 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
