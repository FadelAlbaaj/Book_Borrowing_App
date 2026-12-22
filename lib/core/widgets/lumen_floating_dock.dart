import 'package:book_borrowing_app/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';



class LumenFloatingDock extends StatelessWidget {
  /// 0: Bag, 1: Orders, 2: Home, 3: Saved, 4: Profile
  static const double dockHeight = 96;
  final int currentIndex;
  final int borrowBagCount;
  final ValueChanged<int> onTabSelected;

  const LumenFloatingDock({
    super.key,
    required this.currentIndex,
    required this.borrowBagCount,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final dockBg = cs.primaryContainer;
    final isHomeActive = currentIndex == 2;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: SizedBox(
          height: 76,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // floating bar
              Container(
                height: 62,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: dockBg,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: AppColors.secondary.withValues(
                      alpha: isDark ? 0.42 : 0.36,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.45),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _DockTab(
                        label: 'Bag',
                        active: currentIndex == 0,
                        onTap: () => onTabSelected(0),
                        icon: _BagIconWithBadge(
                          count: borrowBagCount,
                          active: currentIndex == 0,
                          dockBg: dockBg,
                        ),
                      ),
                    ),

                    Expanded(
                      child: _DockTab(
                        label: 'Borrowing',
                        active: currentIndex == 1,
                        onTap: () => onTabSelected(1),
                        icon: Icon(
                          currentIndex == 1
                              ? Icons.receipt_long_rounded
                              : Icons.receipt_long_outlined,
                          size: 20,
                        ),
                      ),
                    ),

                    //space
                    const SizedBox(width: 66),

                    Expanded(
                      child: _DockTab(
                        label: 'Favorites',
                        active: currentIndex == 3,
                        onTap: () => onTabSelected(3),
                        icon: Icon(
                          currentIndex == 3
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 20,
                        ),
                      ),
                    ),

                    Expanded(
                      child: _DockTab(
                        label: 'Profile',
                        active: currentIndex == 4,
                        onTap: () => onTabSelected(4),
                        icon: Icon(
                          currentIndex == 4
                              ? Icons.person_rounded
                              : Icons.person_outline_rounded,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Align(
                alignment: Alignment.topCenter,
                child: GestureDetector(
                  onTap: () => onTabSelected(2),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 54,
                    height: 54,
                    transform: Matrix4.translationValues(
                      0,
                      isHomeActive ? -2 : 0,
                      0,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.primary, AppColors.heroMidLight],
                      ),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(19),
                        bottom: Radius.circular(25),
                      ),
                      border: Border.all(
                        color: AppColors.secondary,
                        width: 2.5,
                      ),
                      boxShadow: [
                        if (isHomeActive)
                          BoxShadow(
                            color: AppColors.secondary.withValues(alpha: 0.48),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.36),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.home_rounded,
                      size: 24,
                      color: AppColors.background,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockTab extends StatelessWidget {
  final Widget icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _DockTab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.secondary : AppColors.muted;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 180),
        offset: active ? const Offset(0, -0.03) : Offset.zero,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconTheme(
              data: IconThemeData(color: color),
              child: icon,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: active ? 16 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BagIconWithBadge extends StatelessWidget {
  final int count;
  final bool active;
  final Color dockBg;

  const _BagIconWithBadge({
    required this.count,
    required this.active,
    required this.dockBg,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(
          active ? Icons.shopping_bag_rounded : Icons.shopping_bag_outlined,
          size: 20,
        ),
        if (count > 0)
          PositionedDirectional(
            top: -6,
            end: -9,
            child: Container(
              constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: dockBg, width: 1.5),
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                  height: 1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
