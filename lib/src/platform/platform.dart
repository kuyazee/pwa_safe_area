/// Platform facade for the safe-area interop.
///
/// Conditionally resolves to the no-op [io stub][platform_io] on native/VM
/// targets and to the real [web implementation][platform_web] when
/// `dart:js_interop` is available (Flutter web). Feature code imports this file
/// only; it never imports the concrete implementations directly.
library;

export 'platform_io.dart' if (dart.library.js_interop) 'platform_web.dart';
