import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';

/// Large shortcut action tile (`Save [F12]`, `Exit [ESC]`) shared across utility screens.
class UtilityActionCard extends StatelessWidget {
  const UtilityActionCard({
    super.key,
    required this.icon,
    required this.label,
    required this.shortcut,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
    this.height = 88,
    this.iconSize = 32,
  });

  final IconData icon;
  final String label;
  final String shortcut;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback? onPressed;
  final double height;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppSizes.radiusCard);

    return SizedBox(
      height: height,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: foregroundColor.withValues(alpha: 0.35)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: iconSize, color: foregroundColor),
                  const SizedBox(height: AppSizes.spaceXs),
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      height: 1.15,
                      color: posColors.cardContent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '[$shortcut]',
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      color: foregroundColor,
                      fontWeight: FontWeight.w700,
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
