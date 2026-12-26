import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../data/models/user_rights.dart';
import '../../../widgets/utility_popup_box.dart';

/// Responsive vertical sizing tokens so all 7 permission cards fit with zero vertical
/// scroll on desktop (`1280x568` shell body and `1920x1080`) using Master typography.
@immutable
class UserRightsMetrics {
  const UserRightsMetrics({
    required this.bannerHeight,
    required this.userBarHeight,
    required this.moduleHeaderHeight,
    required this.rowHeight,
    required this.selectHeight,
    required this.selectWidth,
    required this.fontSize,
    required this.sectionGap,
    required this.actionHeight,
  });

  final double bannerHeight;
  final double userBarHeight;
  final double moduleHeaderHeight;
  final double rowHeight;
  final double selectHeight;
  final double selectWidth;
  final double fontSize;
  final double sectionGap;
  final double actionHeight;

  static const compact = UserRightsMetrics(
    bannerHeight: 30,
    userBarHeight: 30,
    moduleHeaderHeight: 30,
    rowHeight: 26,
    selectHeight: 23,
    selectWidth: 58,
    fontSize: 13.0,
    sectionGap: 6,
    actionHeight: 74,
  );

  static const medium = UserRightsMetrics(
    bannerHeight: 34,
    userBarHeight: 34,
    moduleHeaderHeight: 34,
    rowHeight: 29,
    selectHeight: 25,
    selectWidth: 62,
    fontSize: 13.5,
    sectionGap: 8,
    actionHeight: 82,
  );

  static const regular = UserRightsMetrics(
    bannerHeight: 38,
    userBarHeight: 36,
    moduleHeaderHeight: 38,
    rowHeight: 34,
    selectHeight: 29,
    selectWidth: 66,
    fontSize: 14.0,
    sectionGap: 10,
    actionHeight: 88,
  );

  static UserRightsMetrics forHeight(double maxHeight) {
    if (maxHeight >= 745) return regular;
    if (maxHeight >= 655) return medium;
    return compact;
  }
}

/// Yes/No dropdown box (`Yes (Y)` / `No (N)`) matching Master screen colors and borders.
class UserRightYesNoDropdown extends StatelessWidget {
  const UserRightYesNoDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    required this.width,
    required this.height,
    required this.fontSize,
    this.inDarkHeader = false,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final double width;
  final double height;
  final double fontSize;
  final bool inDarkHeader;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;

    return UtilityPopupBox<bool>(
      value: value,
      items: const [true, false],
      closedLabel: value ? 'Y' : 'N',
      itemLabelBuilder: (v) => v ? 'Yes (Y)' : 'No (N)',
      width: width,
      height: height,
      fontSize: fontSize,
      fillColor: value ? posColors.addBg : posColors.fieldBackground,
      borderColor: value
          ? posColors.addIcon
          : (inDarkHeader ? posColors.onHeader.withValues(alpha: 0.7) : posColors.fieldBorder),
      textColor: value ? posColors.addIcon : colorScheme.onSurface,
      iconColor: value ? posColors.addIcon : posColors.cardContent,
      onSelected: onChanged,
    );
  }
}

/// Single permission group card (`POS`, `PRODUCTION`, `INVENTORY`, `FA`, `PAYROLL`, `MASTER`, `UTILITY`).
class UserRightsModuleCard extends StatelessWidget {
  const UserRightsModuleCard({
    super.key,
    required this.module,
    required this.metrics,
    required this.icon,
    required this.onToggleModule,
    required this.onTogglePermission,
  });

  final UserRightsModule module;
  final UserRightsMetrics metrics;
  final IconData icon;
  final ValueChanged<bool> onToggleModule;
  final void Function(String permissionKey, bool allowed) onTogglePermission;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: posColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: metrics.moduleHeaderHeight,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
            color: posColors.headerBackground,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(icon, size: 17, color: posColors.onHeader),
                const SizedBox(width: AppSizes.spaceXs),
                Expanded(
                  child: Text(
                    module.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: metrics.fontSize,
                      fontWeight: FontWeight.w800,
                      color: posColors.onHeader,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                Text(
                  '${module.enabledCount}/${module.permissions.length}',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                    color: posColors.onHeader.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: AppSizes.spaceSm),
                UserRightYesNoDropdown(
                  value: module.moduleEnabled,
                  width: metrics.selectWidth,
                  height: metrics.selectHeight,
                  fontSize: metrics.fontSize,
                  inDarkHeader: true,
                  onChanged: onToggleModule,
                ),
              ],
            ),
          ),
          for (int i = 0; i < module.permissions.length; i++)
            _PermissionRow(
              item: module.permissions[i],
              isEven: i.isEven,
              metrics: metrics,
              onChanged: (allowed) =>
                  onTogglePermission(module.permissions[i].key, allowed),
            ),
        ],
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.item,
    required this.isEven,
    required this.metrics,
    required this.onChanged,
  });

  final UserPermissionItem item;
  final bool isEven;
  final UserRightsMetrics metrics;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: metrics.rowHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
      decoration: BoxDecoration(
        color: isEven
            ? colorScheme.surface
            : posColors.pageBackground.withValues(alpha: 0.35),
        border: Border(
          top: BorderSide(color: posColors.cardBorder.withValues(alpha: 0.5)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: InkWell(
              onTap: () => onChanged(!item.allowed),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: metrics.fontSize,
                    color: posColors.cardContent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceXs),
          UserRightYesNoDropdown(
            value: item.allowed,
            width: metrics.selectWidth,
            height: metrics.selectHeight,
            fontSize: metrics.fontSize,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
