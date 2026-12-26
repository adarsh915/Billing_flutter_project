import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';

/// Dialog for inspecting or editing module permissions assigned to a POS user.
class UserRightsDialog extends StatefulWidget {
  const UserRightsDialog({
    super.key,
    required this.userName,
    required this.availableRights,
    required this.selectedRights,
    required this.readOnly,
  });

  final String userName;
  final List<String> availableRights;
  final List<String> selectedRights;
  final bool readOnly;

  static Future<List<String>?> show(
    BuildContext context, {
    required String userName,
    required List<String> availableRights,
    required List<String> selectedRights,
    required bool readOnly,
  }) {
    return showDialog<List<String>>(
      context: context,
      builder: (_) => UserRightsDialog(
        userName: userName,
        availableRights: availableRights,
        selectedRights: selectedRights,
        readOnly: readOnly,
      ),
    );
  }

  @override
  State<UserRightsDialog> createState() => _UserRightsDialogState();
}

class _UserRightsDialogState extends State<UserRightsDialog> {
  late Set<String> _draft;

  @override
  void initState() {
    super.initState();
    _draft = Set<String>.from(widget.selectedRights);
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      backgroundColor: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.masterCardRadius),
        side: BorderSide(color: posColors.cardBorder),
      ),
      title: Row(
        children: [
          Icon(Icons.verified_user_rounded, color: posColors.accent),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            child: Text(
              widget.userName.isEmpty
                  ? 'User Rights'
                  : 'Rights — ${widget.userName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final right in widget.availableRights)
                CheckboxListTile(
                  key: ValueKey('right_$right'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    right,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  value: _draft.contains(right),
                  onChanged: widget.readOnly
                      ? null
                      : (checked) {
                          setState(() {
                            if (checked ?? false) {
                              _draft.add(right);
                            } else {
                              _draft.remove(right);
                            }
                          });
                        },
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.readOnly ? 'Close' : 'Cancel'),
        ),
        if (!widget.readOnly)
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_draft.toList()),
            child: const Text('Apply'),
          ),
      ],
    );
  }
}
