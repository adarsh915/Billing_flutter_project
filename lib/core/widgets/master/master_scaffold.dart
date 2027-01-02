import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import 'master_title_bar.dart';

/// Shared Master screen layout: white form card with title bar, form area, right action column,
/// bottom navigator/exit bar, and docked (wide) or slide-over (narrow) lookup panel.
class MasterScaffold extends StatelessWidget {
  const MasterScaffold({
    super.key,
    required this.titleIcon,
    required this.title,
    this.subtitle,
    required this.formBody,
    required this.actions,
    required this.navigator,
    required this.exitButton,
    required this.lookupPanel,
    required this.isLookupOpen,
    required this.onDismissLookup,
    this.formScrollable = true,
  });

  final IconData titleIcon;
  final String title;
  final String? subtitle;
  final Widget formBody;
  final List<Widget> actions;
  final Widget navigator;
  final Widget exitButton;
  final Widget lookupPanel;
  final bool isLookupOpen;
  final VoidCallback onDismissLookup;
  final bool formScrollable;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;

    return ColoredBox(
      color: posColors.pageBackground,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide =
              constraints.maxWidth >= AppSizes.masterLookupDockBreakpoint;
          final compactActions = constraints.maxWidth < 760;

          final formCard = Container(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(AppSizes.masterCardRadius),
              border: Border.all(color: posColors.cardBorder),
              boxShadow: [
                BoxShadow(
                  color: posColors.cardShadow,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MasterTitleBar(
                  icon: titleIcon,
                  title: title,
                  subtitle: subtitle,
                ),
                Expanded(
                  child: compactActions
                      ? SingleChildScrollView(
                          padding: const EdgeInsets.all(AppSizes.spaceXl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              formBody,
                              const SizedBox(height: AppSizes.spaceXl),
                              Wrap(
                                spacing: AppSizes.spaceMd,
                                runSpacing: AppSizes.spaceMd,
                                alignment: WrapAlignment.center,
                                children: actions,
                              ),
                            ],
                          ),
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: formScrollable
                                  ? SingleChildScrollView(
                                      padding: const EdgeInsets.all(
                                        AppSizes.spaceXl,
                                      ),
                                      child: formBody,
                                    )
                                  : Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSizes.spaceLg,
                                        vertical: AppSizes.spaceMd,
                                      ),
                                      child: formBody,
                                    ),
                            ),
                            Container(
                              width: 1,
                              margin: const EdgeInsets.symmetric(
                                vertical: AppSizes.spaceLg,
                              ),
                              color: posColors.cardBorder.withValues(
                                alpha: 0.7,
                              ),
                            ),
                            SizedBox(
                              width: AppSizes.masterActionColumnWidth,
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSizes.spaceLg,
                                  vertical: AppSizes.spaceLg,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (var i = 0; i < actions.length; i++) ...[
                                      actions[i],
                                      if (i < actions.length - 1)
                                        const SizedBox(
                                          height: AppSizes.spaceMd + 2,
                                        ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
                Container(
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.masterBottomBarHeight,
                  ),
                  decoration: BoxDecoration(
                    color: posColors.softBlueBar,
                    border: Border(
                      top: BorderSide(color: posColors.cardBorder),
                    ),
                  ),
                  child: compactActions
                      ? Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.spaceXl,
                            vertical: AppSizes.spaceMd,
                          ),
                          child: Wrap(
                            spacing: AppSizes.spaceLg,
                            runSpacing: AppSizes.spaceMd,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              navigator,
                              exitButton,
                            ],
                          ),
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSizes.spaceXl,
                                  vertical: AppSizes.spaceMd,
                                ),
                                child: navigator,
                              ),
                            ),
                            const SizedBox(width: 1),
                            SizedBox(
                              width: AppSizes.masterActionColumnWidth,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSizes.spaceLg,
                                  vertical: AppSizes.spaceMd,
                                ),
                                child: Center(child: exitButton),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          );

          final content = Padding(
            padding: const EdgeInsets.all(AppSizes.spaceLg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: formCard),
                if (isWide && isLookupOpen) ...[
                  const SizedBox(width: AppSizes.spaceLg),
                  SizedBox(
                    width: AppSizes.masterLookupWidth,
                    child: lookupPanel,
                  ),
                ],
              ],
            ),
          );

          if (isWide || !isLookupOpen) {
            return content;
          }

          // Narrow screen: slide-over lookup drawer over subtle scrim.
          return Stack(
            children: [
              content,
              Positioned.fill(
                child: GestureDetector(
                  onTap: onDismissLookup,
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.3),
                  ),
                ),
              ),
              Positioned(
                top: AppSizes.spaceLg,
                right: AppSizes.spaceLg,
                bottom: AppSizes.spaceLg,
                width: (constraints.maxWidth - AppSizes.spaceXxl)
                    .clamp(240.0, AppSizes.masterLookupWidth),
                child: lookupPanel,
              ),
            ],
          );
        },
      ),
    );
  }
}
