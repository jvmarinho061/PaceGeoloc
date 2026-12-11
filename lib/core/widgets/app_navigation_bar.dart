import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';

enum AppDestination {
  home('Início', AppIcons.home),
  activity('Atividade', AppIcons.activity),
  goals('Metas', AppIcons.target),
  profile('Perfil', AppIcons.profile);

  const AppDestination(this.label, this.icon);

  final String label;
  final AppIcons icon;
}

class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final AppDestination selected;
  final ValueChanged<AppDestination> onSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.navigationBackground,
        border: Border(top: BorderSide(color: AppColors.surfaceBorder)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 15),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            11,
            AppSpacing.md,
            0,
          ),
          child: Row(
            children: [
              for (final destination in AppDestination.values)
                Expanded(
                  child: _NavigationItem(
                    destination: destination,
                    isSelected: destination == selected,
                    onTap: () => onSelected(destination),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.destination,
    required this.isSelected,
    required this.onTap,
  });

  static const _duration = Duration(milliseconds: 220);
  static const _curve = Curves.easeOutCubic;

  final AppDestination destination;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: destination.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(
            end: isSelected ? AppColors.accent : AppColors.textSecondary,
          ),
          duration: _duration,
          curve: _curve,
          builder: (context, color, _) => Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 3,
            children: [
              AnimatedContainer(
                duration: _duration,
                curve: _curve,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.accentContainer
                      : AppColors.accentContainer.withValues(alpha: 0),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: AnimatedScale(
                  scale: isSelected ? 1 : 0.92,
                  duration: _duration,
                  curve: _curve,
                  child: AppIcon(destination.icon, color: color),
                ),
              ),
              Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.navigation.copyWith(
                  color: color,
                  fontWeight: isSelected ? FontWeight.w600 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
