import 'dart:io';

import 'database_file_picker.dart';

/// Windows desktop implementation launching the native Explorer `OpenFileDialog`.
class _IoDatabaseFilePicker implements DatabaseFilePicker {
  static final RegExp _safeExt = RegExp(r'^[a-zA-Z0-9]+$');

  @override
  bool get isNativeSupported => Platform.isWindows;

  String _psQuote(String value) => "'${value.replaceAll("'", "''")}'";

  @override
  Future<String?> pickFile({
    required String dialogTitle,
    required String filterLabel,
    required List<String> extensions,
  }) async {
    if (!Platform.isWindows) return null;

    final safeExts =
        extensions.where((e) => _safeExt.hasMatch(e)).toList(growable: false);
    final pattern =
        safeExts.isEmpty ? '*.*' : safeExts.map((e) => '*.$e').join(';');
    final filter = '$filterLabel ($pattern)|$pattern|All Files (*.*)|*.*';

    final script = [
      'Add-Type -AssemblyName System.Windows.Forms',
      '[System.Windows.Forms.Application]::EnableVisualStyles()',
      r'$dialog = New-Object System.Windows.Forms.OpenFileDialog',
      '\$dialog.Title = ${_psQuote(dialogTitle)}',
      '\$dialog.Filter = ${_psQuote(filter)}',
      if (safeExts.isNotEmpty) '\$dialog.FileName = ${_psQuote('*.${safeExts.first}')}',
      r'$dialog.RestoreDirectory = $true',
      r'$owner = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true; ShowInTaskbar = $false }',
      r'try { if ($dialog.ShowDialog($owner) -eq [System.Windows.Forms.DialogResult]::OK) { Write-Output $dialog.FileName } } finally { $owner.Dispose() }',
    ].join('; ');

    final result = await Process.run(
      'powershell',
      ['-NoProfile', '-STA', '-Command', script],
    );
    if (result.exitCode != 0) {
      throw ProcessException(
        'powershell',
        const ['-STA', 'OpenFileDialog'],
        '${result.stderr}'.trim(),
        result.exitCode,
      );
    }
    final picked = '${result.stdout}'.trim();
    return picked.isEmpty ? null : picked;
  }
}

DatabaseFilePicker createDatabaseFilePickerImpl() => _IoDatabaseFilePicker();
