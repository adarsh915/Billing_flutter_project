import 'database_file_picker_stub.dart'
    if (dart.library.io) 'database_file_picker_io.dart'
    if (dart.library.js_interop) 'database_file_picker_web.dart';

/// Platform abstraction for opening the OS File Manager / Open File dialog.
abstract class DatabaseFilePicker {
  bool get isNativeSupported;

  Future<String?> pickFile({
    required String dialogTitle,
    required String filterLabel,
    required List<String> extensions,
  });
}

/// Returns the platform-appropriate [DatabaseFilePicker] implementation.
DatabaseFilePicker createPlatformDatabaseFilePicker() =>
    createDatabaseFilePickerImpl();
