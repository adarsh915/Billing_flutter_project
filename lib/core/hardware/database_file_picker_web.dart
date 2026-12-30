import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'database_file_picker.dart';

/// Web browser implementation opening the OS File Manager via `<input type="file">`.
class _WebDatabaseFilePicker implements DatabaseFilePicker {
  static final RegExp _safeExt = RegExp(r'^[a-zA-Z0-9]+$');

  @override
  bool get isNativeSupported => true;

  @override
  Future<String?> pickFile({
    required String dialogTitle,
    required String filterLabel,
    required List<String> extensions,
  }) {
    final completer = Completer<String?>();
    final document = globalContext['document'] as JSObject;
    final input =
        document.callMethod<JSObject>('createElement'.toJS, 'input'.toJS);
    input['type'] = 'file'.toJS;

    final safeExts =
        extensions.where((e) => _safeExt.hasMatch(e)).toList(growable: false);
    if (safeExts.isNotEmpty) {
      input['accept'] = safeExts.map((e) => '.$e').join(',').toJS;
    }

    final style = input['style'] as JSObject;
    style['display'] = 'none'.toJS;

    final body = document['body'] as JSObject?;
    body?.callMethod<JSAny?>('appendChild'.toJS, input);

    void finish(String? value) {
      if (completer.isCompleted) return;
      input.callMethod<JSAny?>('remove'.toJS);
      completer.complete(value);
    }

    late final JSFunction onChange;
    late final JSFunction onCancel;
    late final JSFunction onWindowFocus;

    void cleanup() {
      input.callMethod<JSAny?>(
        'removeEventListener'.toJS,
        'change'.toJS,
        onChange,
      );
      input.callMethod<JSAny?>(
        'removeEventListener'.toJS,
        'cancel'.toJS,
        onCancel,
      );
      globalContext.callMethod<JSAny?>(
        'removeEventListener'.toJS,
        'focus'.toJS,
        onWindowFocus,
      );
    }

    onChange = ((JSAny? _) {
      cleanup();
      final files = input['files'] as JSObject?;
      final count = (files?['length'] as JSNumber?)?.toDartInt ?? 0;
      if (count <= 0) {
        finish(null);
        return;
      }
      final file = files?.callMethod<JSObject?>('item'.toJS, 0.toJS);
      final name = (file?['name'] as JSString?)?.toDart;
      finish((name == null || name.isEmpty) ? null : name);
    }).toJS;

    onCancel = ((JSAny? _) {
      cleanup();
      finish(null);
    }).toJS;

    // Fallback for browsers where cancelling `<input type="file">` does not fire `cancel`.
    onWindowFocus = ((JSAny? _) {
      Timer(const Duration(milliseconds: 450), () {
        if (!completer.isCompleted) {
          cleanup();
          finish(null);
        }
      });
    }).toJS;

    input.callMethod<JSAny?>('addEventListener'.toJS, 'change'.toJS, onChange);
    input.callMethod<JSAny?>('addEventListener'.toJS, 'cancel'.toJS, onCancel);
    globalContext.callMethod<JSAny?>(
      'addEventListener'.toJS,
      'focus'.toJS,
      onWindowFocus,
    );

    input.callMethod<JSAny?>('click'.toJS);
    return completer.future;
  }
}

DatabaseFilePicker createDatabaseFilePickerImpl() => _WebDatabaseFilePicker();
