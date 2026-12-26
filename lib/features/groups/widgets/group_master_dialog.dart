import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';

/// Action option inside the Group Master chooser popup.
enum GroupMasterChoice {
  department('DEPARTMENT'),
  menu('MENU');

  const GroupMasterChoice(this.label);

  final String label;
}

/// Responsive themed popup opened from `Master → Group Master`.
class GroupMasterDialog extends StatelessWidget {
  const GroupMasterDialog({
    super.key,
    required this.onSelect,
  });

  final ValueChanged<GroupMasterChoice> onSelect;

  /// Opens the dialog and returns the chosen [GroupMasterChoice], or `null` if dismissed.
  static Future<GroupMasterChoice?> show(BuildContext context) {
    return showDialog<GroupMasterChoice>(
      context: context,
      builder: (dialogContext) => GroupMasterDialog(
        onSelect: (choice) => Navigator.of(dialogContext).pop(choice),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final dialogWidth = (screenWidth - AppSizes.spaceXxl * 2).clamp(260.0, 560.0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AppSizes.spaceXl),
      child: Container(
        width: dialogWidth,
        constraints: const BoxConstraints(minHeight: 260),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(AppSizes.masterCardRadius),
          border: Border.all(color: posColors.cardBorder),
          boxShadow: [
            BoxShadow(
              color: posColors.cardShadow.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: AppSizes.masterTitleBarHeight,
              color: posColors.headerBackground,
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
              child: Row(
                children: [
                  Icon(
                    Icons.groups_rounded,
                    color: posColors.onHeader,
                    size: 24,
                  ),
                  const SizedBox(width: AppSizes.spaceMd),
                  Container(
                    width: 1,
                    height: 20,
                    color: posColors.headerDivider,
                  ),
                  const SizedBox(width: AppSizes.spaceMd),
                  Expanded(
                    child: Text(
                      'GROUP MASTER',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        color: posColors.onHeader,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Material(
                    color: posColors.cancelIcon,
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      child: SizedBox(
                        width: 30,
                        height: 28,
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: posColors.onHeader,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.spaceXl),
              child: Wrap(
                spacing: AppSizes.spaceLg,
                runSpacing: AppSizes.spaceLg,
                children: [
                  _GroupOptionCard(
                    key: const ValueKey('group_option_department'),
                    icon: Icons.business_rounded,
                    label: GroupMasterChoice.department.label,
                    onTap: () => onSelect(GroupMasterChoice.department),
                  ),
                  _GroupOptionCard(
                    key: const ValueKey('group_option_menu'),
                    icon: Icons.menu_rounded,
                    label: GroupMasterChoice.menu.label,
                    onTap: () => onSelect(GroupMasterChoice.menu),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 88),
          ],
        ),
      ),
    );
  }
}

class _GroupOptionCard extends StatefulWidget {
  const _GroupOptionCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  State<_GroupOptionCard> createState() => _GroupOptionCardState();
}

class _GroupOptionCardState extends State<_GroupOptionCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;
    final borderRadius = BorderRadius.circular(AppSizes.radiusCard);

    return SizedBox(
      width: 176,
      height: 92,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(
              color: posColors.cardShadow,
              blurRadius: AppSizes.cardShadowBlur,
              offset: const Offset(0, AppSizes.cardShadowOffsetY),
            ),
          ],
        ),
        child: Material(
          color: _hovered
              ? posColors.cardHoverBackground
              : posColors.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius,
            side: BorderSide(
              color:
                  _hovered ? posColors.cardHoverBorder : posColors.cardBorder,
              width: _hovered ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHover: (hovered) {
              if (_hovered != hovered) {
                setState(() => _hovered = hovered);
              }
            },
            hoverColor: posColors.cardHoverBackground,
            splashColor: posColors.accent.withValues(alpha: 0.16),
            borderRadius: borderRadius,
            child: Row(
              children: [
                Container(
                  width: 6,
                  color: posColors.headerBackground,
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        widget.icon,
                        size: 32,
                        color: posColors.cardContent,
                      ),
                      const SizedBox(height: AppSizes.spaceSm),
                      Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: posColors.cardContent,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
