import 'database_file_picker.dart';

class _StubDatabaseFilePicker implements DatabaseFilePicker {
  @override
  bool get isNativeSupported => false;

  @override
  Future<String?> pickFile({
    required String dialogTitle,
    required String filterLabel,
    required List<String> extensions,
  }) async {
    return null;
  }
}

DatabaseFilePicker createDatabaseFilePickerImpl() => _StubDatabaseFilePicker();
