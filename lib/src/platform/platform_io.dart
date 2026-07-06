import 'package:flutter/widgets.dart';

/// Native/VM no-op: there is no viewport meta tag to fix off the web.
///
/// Unlike some packages that `throw UnsupportedError` in their native stub,
/// this is a friendly no-op — calling the web-only entry points on native is
/// harmless, so cross-platform apps can call [setupViewportFit] unconditionally
/// without a `kIsWeb` guard.
void setupViewportFit() {}

/// Native/VM no-op: the framework already delivers real safe-area insets, so
/// this returns [EdgeInsets.zero] and the merge falls back to engine values.
EdgeInsets readSafeAreaInsets() => EdgeInsets.zero;

/// Native/VM no-op: an empty stream — there is nothing to observe off the web.
Stream<EdgeInsets> safeAreaInsetsStream() => const Stream<EdgeInsets>.empty();
