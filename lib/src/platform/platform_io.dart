import 'package:flutter/widgets.dart';

/// No-op on native platforms, which have no viewport meta tag.
void setupViewportFit() {}

/// Native/VM no-op: the framework already delivers real safe-area insets, so
/// this returns [EdgeInsets.zero] and the merge falls back to engine values.
EdgeInsets readSafeAreaInsets() => EdgeInsets.zero;

/// Native/VM no-op: an empty stream because there is no CSS viewport.
Stream<EdgeInsets> safeAreaInsetsStream() => const Stream<EdgeInsets>.empty();
