import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/router/app_router.dart';
import '../../../../../core/shortcuts/master_shortcuts.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../core/widgets/confirm_dialog.dart';
import '../../../../../core/widgets/error_state.dart';
import '../../../../../core/widgets/loading_state.dart';
import '../../../../../data/dummy/import_database_dummy.dart';
import '../../../../../data/models/import_database.dart';
import '../../../widgets/utility_action_card.dart';
import '../../../widgets/utility_date_box.dart';
import '../providers/import_database_provider.dart';
import '../widgets/import_database_widgets.dart';

/// Import Database from Other Database screen under Utilities (`/utilities/import-database`).
class ImportDatabaseScreen extends ConsumerStatefulWidget {
  const ImportDatabaseScreen({super.key});

  @override
  ConsumerState<ImportDatabaseScreen> createState() =>
      _ImportDatabaseScreenState();
}

class _ImportDatabaseScreenState extends ConsumerState<ImportDatabaseScreen> {
  final _mdbCtrl = TextEditingController(
    text: ImportDatabaseDummy.sampleMdbFiles.first,
  );
  final _serverCtrl =
      TextEditingController(text: ImportDatabaseDummy.defaultServer);
  final _dbNameCtrl =
      TextEditingController(text: ImportDatabaseDummy.defaultDatabase);
  final _loginCtrl =
      TextEditingController(text: ImportDatabaseDummy.defaultLoginId);
  final _passwordCtrl = TextEditingController();

  DateTime _fromDateUtc = ImportDatabaseDummy.defaultFromDateUtc;
  DateTime _toDateUtc = ImportDatabaseDummy.defaultToDateUtc;
  DatabaseSourceEngine _engine = DatabaseSourceEngine.access;
  Set<ImportScopeOption> _selectedScopes = {
    ImportScopeOption.user,
    ImportScopeOption.sale,
  };
  String _statusText = 'Ready to import database';
  bool _statusIsError = false;

  @override
  void dispose() {
    _mdbCtrl.dispose();
    _serverCtrl.dispose();
    _dbNameCtrl.dispose();
    _loginCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  DatabaseImportConfig _buildConfig() {
    return DatabaseImportConfig(
      fromDateUtc: _fromDateUtc,
      toDateUtc: _toDateUtc,
      engine: _engine,
      selectedScopes: _selectedScopes,
      accessFilePath: _mdbCtrl.text.trim(),
      serverName: _serverCtrl.text.trim(),
      databaseName: _dbNameCtrl.text.trim(),
      loginId: _loginCtrl.text.trim(),
      password: _passwordCtrl.text,
    );
  }

  Future<void> _pickDatabaseFile(DatabaseSourceEngine engine) async {
    final isAccess = engine == DatabaseSourceEngine.access;
    final picker = ref.read(databaseFilePickerProvider);
    if (picker.isNativeSupported) {
      try {
        final picked = await picker.pickFile(
          dialogTitle: 'Open',
          filterLabel: isAccess ? 'MDB Files' : 'SQL Files',
          extensions:
              isAccess ? const ['mdb', 'accdb'] : const ['sql', 'mdf', 'bak'],
        );
        if (picked != null && picked.isNotEmpty && mounted) {
          setState(() {
            if (isAccess) {
              _mdbCtrl.text = picked;
              _statusText = 'Selected Access file: $picked';
            } else {
              _dbNameCtrl.text = picked;
              _statusText = 'Selected SQL file: $picked';
            }
            _statusIsError = false;
          });
        }
      } catch (err) {
        if (!mounted) return;
        setState(() {
          _statusText = 'Unable to open file manager: $err';
          _statusIsError = true;
        });
      }
      return;
    }

    // Fallback dialog on platforms where native file dialogs are unavailable.
    final files = isAccess
        ? await ref.read(importMdbPresetsProvider.future)
        : ImportDatabaseDummy.sampleSqlFiles;
    if (!mounted) return;
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isAccess
              ? 'Select Access Database (*.mdb)'
              : 'Select SQL Database (*.sql, *.mdf, *.bak)',
        ),
        content: SizedBox(
          width: 420,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: files.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final path = files[index];
              return ListTile(
                leading: const Icon(Icons.storage_rounded),
                title: Text(path),
                onTap: () => Navigator.of(context).pop(path),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        if (isAccess) {
          _mdbCtrl.text = picked;
          _statusText = 'Selected Access file: $picked';
        } else {
          _dbNameCtrl.text = picked;
          _statusText = 'Selected SQL file: $picked';
        }
        _statusIsError = false;
      });
    }
  }

  Future<void> _testConnection() async {
    try {
      final msg = await ref
          .read(importDatabaseRepositoryProvider)
          .testConnection(_buildConfig());
      if (!mounted) return;
      setState(() {
        _statusText = msg;
        _statusIsError = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _statusText = err
            .toString()
            .replaceFirst('FormatException: ', '')
            .replaceFirst('Bad state: ', '');
        _statusIsError = true;
      });
    }
  }

  Future<void> _onProceed() async {
    final config = _buildConfig();
    if (config.selectedScopes.isEmpty) {
      setState(() {
        _statusText = 'Please select at least one module to import.';
        _statusIsError = true;
      });
      return;
    }

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Confirm Database Import',
      message:
          'Import ${config.selectedScopes.length} selected module(s) from ${config.engine.label} source into SmartServ POS?',
      confirmLabel: 'Proceed Import',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    try {
      final summary = await ref
          .read(importDatabaseExecutionProvider.notifier)
          .runImport(config);
      if (!mounted) return;
      setState(() {
        _statusText =
            'Completed: ${summary.totalImported} imported, ${summary.totalSkipped} skipped (${summary.durationMs} ms).';
        _statusIsError = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _statusText = err
            .toString()
            .replaceFirst('FormatException: ', '')
            .replaceFirst('Bad state: ', '');
        _statusIsError = true;
      });
    }
  }

  void _onExit() {
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final execAsync = ref.watch(importDatabaseExecutionProvider);

    final isAccess = _engine == DatabaseSourceEngine.access;
    final isSql = _engine == DatabaseSourceEngine.sql;

    final leftForm = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, dateConstraints) {
            final statusPill = Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: _statusIsError ? posColors.deleteBg : posColors.addBg,
                borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
                border: Border.all(
                  color: (_statusIsError
                          ? posColors.deleteIcon
                          : posColors.addIcon)
                      .withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                _statusText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color:
                      _statusIsError ? posColors.deleteIcon : posColors.addIcon,
                ),
              ),
            );

            if (dateConstraints.maxWidth >= 500) {
              return Row(
                children: [
                  UtilityDateBox(
                    label: 'From :',
                    valueUtc: _fromDateUtc,
                    onChanged: (d) => setState(() {
                      _fromDateUtc = d;
                      if (d.isAfter(_toDateUtc)) _toDateUtc = d;
                    }),
                  ),
                  const SizedBox(width: AppSizes.spaceSm),
                  UtilityDateBox(
                    label: 'To :',
                    valueUtc: _toDateUtc,
                    onChanged: (d) => setState(() {
                      _toDateUtc = d;
                      if (d.isBefore(_fromDateUtc)) _fromDateUtc = d;
                    }),
                  ),
                  const SizedBox(width: AppSizes.spaceSm),
                  Expanded(child: statusPill),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSizes.spaceSm,
                  runSpacing: AppSizes.spaceXs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    UtilityDateBox(
                      label: 'From :',
                      valueUtc: _fromDateUtc,
                      onChanged: (d) => setState(() {
                        _fromDateUtc = d;
                        if (d.isAfter(_toDateUtc)) _toDateUtc = d;
                      }),
                    ),
                    UtilityDateBox(
                      label: 'To :',
                      valueUtc: _toDateUtc,
                      onChanged: (d) => setState(() {
                        _toDateUtc = d;
                        if (d.isBefore(_fromDateUtc)) _fromDateUtc = d;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.spaceXs),
                statusPill,
              ],
            );
          },
        ),
        const SizedBox(height: AppSizes.spaceSm),
        ImportScopePanel(
          engine: _engine,
          selectedScopes: _selectedScopes,
          onEngineChanged: (e) => setState(() {
            _engine = e;
            _statusIsError = false;
          }),
          onToggleScope: (scope, selected) => setState(() {
            _selectedScopes = {
              ..._selectedScopes,
              if (selected) scope,
            };
            if (!selected) {
              _selectedScopes = Set.of(_selectedScopes)..remove(scope);
            }
          }),
          onSelectAll: () => setState(
            () => _selectedScopes = ImportScopeOption.values.toSet(),
          ),
          onClearAll: () => setState(() => _selectedScopes = {}),
        ),
        const SizedBox(height: AppSizes.spaceSm),
        ImportFieldRow(
          label: 'Access Database',
          controller: _mdbCtrl,
          enabled: isAccess,
          hintText: '*.mdb',
          trailing: _DatabaseSelectButton(
            onPressed: isAccess
                ? () => _pickDatabaseFile(DatabaseSourceEngine.access)
                : null,
          ),
        ),
        ImportFieldRow(
          label: 'Database Server',
          controller: _serverCtrl,
          enabled: isSql,
          hintText: r'.\SQLEXPRESS',
        ),
        ImportFieldRow(
          label: 'Database Name',
          controller: _dbNameCtrl,
          enabled: isSql,
          hintText: 'SmartServ_HO',
          trailing: _DatabaseSelectButton(
            onPressed: isSql
                ? () => _pickDatabaseFile(DatabaseSourceEngine.sql)
                : null,
          ),
        ),
        ImportFieldRow(
          label: 'Login Id',
          controller: _loginCtrl,
          enabled: isSql,
          hintText: 'sa',
        ),
        ImportFieldRow(
          label: 'Database Password',
          controller: _passwordCtrl,
          enabled: isSql,
          obscureText: true,
          hintText: 'Password',
        ),
        const SizedBox(height: AppSizes.spaceSm),
        Row(
          children: [
            Expanded(
              child: UtilityActionCard(
                height: 70,
                iconSize: 26,
                icon: Icons.check_rounded,
                label: execAsync.isLoading ? 'Importing...' : 'Proceed',
                shortcut: 'F12',
                backgroundColor: posColors.addBg,
                foregroundColor: posColors.addIcon,
                onPressed: execAsync.isLoading ? null : _onProceed,
              ),
            ),
            const SizedBox(width: AppSizes.spaceSm),
            OutlinedButton.icon(
              onPressed: execAsync.isLoading ? null : _testConnection,
              icon: Icon(Icons.cable_rounded,
                  size: 18, color: posColors.editIcon),
              label: const Text('Test Link'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(116, 70),
                side: BorderSide(color: posColors.fieldBorder),
                foregroundColor: posColors.cardContent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusCard),
                ),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.spaceSm),
            Expanded(
              child: UtilityActionCard(
                height: 70,
                iconSize: 26,
                icon: Icons.cancel_rounded,
                label: 'Exit',
                shortcut: 'ESC',
                backgroundColor: posColors.cancelBg,
                foregroundColor: posColors.cancelIcon,
                onPressed: _onExit,
              ),
            ),
          ],
        ),
      ],
    );

    final rightResults = execAsync.when(
      loading: () =>
          const LoadingState(message: 'Importing records from database...'),
      error: (err, _) => ErrorState(
        message: err
            .toString()
            .replaceFirst('FormatException: ', '')
            .replaceFirst('Bad state: ', ''),
        onRetry: _onProceed,
      ),
      data: (summary) => ImportResultPanel(
        summary: summary,
        selectedScopes: _selectedScopes,
      ),
    );

    return CallbackShortcuts(
      bindings: {
        MasterShortcuts.save: _onProceed,
        MasterShortcuts.exit: _onExit,
      },
      child: Focus(
        autofocus: true,
        child: ColoredBox(
          color: posColors.pageBackground,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spaceSm),
            child: Container(
              padding: const EdgeInsets.all(AppSizes.spaceMd),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusCard),
                border: Border.all(color: posColors.cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: posColors.cardShadow,
                    blurRadius: AppSizes.cardShadowBlur,
                    offset: const Offset(0, AppSizes.cardShadowOffsetY),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spaceMd,
                    ),
                    decoration: BoxDecoration(
                      color: posColors.headerBackground,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.storage_rounded,
                          size: 19,
                          color: posColors.onHeader,
                        ),
                        const SizedBox(width: AppSizes.spaceSm),
                        Expanded(
                          child: Text(
                            'IMPORT DATABASE FROM OTHER DATABASE',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: posColors.onHeader,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceSm),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth >= 1060) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 56, child: leftForm),
                              const SizedBox(width: AppSizes.spaceMd),
                              Expanded(flex: 44, child: rightResults),
                            ],
                          );
                        }
                        return SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              leftForm,
                              const SizedBox(height: AppSizes.spaceMd),
                              SizedBox(height: 280, child: rightResults),
                            ],
                          ),
                        );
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

class _DatabaseSelectButton extends StatelessWidget {
  const _DatabaseSelectButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    return SizedBox(
      height: 32,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
          side: BorderSide(color: posColors.fieldBorder),
          foregroundColor: posColors.cardContent,
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: const Text('Select'),
      ),
    );
  }
}
