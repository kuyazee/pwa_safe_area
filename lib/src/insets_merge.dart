import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Per-side maximum of the CSS `env(safe-area-inset-*)` values and the engine's
/// reported [MediaQueryData.viewPadding].
///
/// This is the core of the fix: Flutter's web engine can report a bogus partial
/// inset (or zero) on an iOS standalone PWA, so neither source alone is
/// trustworthy. Taking the per-side maximum keeps whichever value is larger,
/// which is always the safe choice for avoiding the notch and home indicator.
///
/// Pure and platform-independent so the merge math is unit-testable without a
/// browser.
EdgeInsets mergeSafeAreaViewPadding({
  required EdgeInsets cssInsets,
  required EdgeInsets engineViewPadding,
}) {
  return EdgeInsets.only(
    left: math.max(cssInsets.left, engineViewPadding.left),
    top: math.max(cssInsets.top, engineViewPadding.top),
    right: math.max(cssInsets.right, engineViewPadding.right),
    bottom: math.max(cssInsets.bottom, engineViewPadding.bottom),
  );
}

/// Resolves the effective [MediaQueryData.padding] from a merged view padding.
///
/// Mirrors Flutter's own relationship `padding = viewPadding - viewInsets`
/// (view insets are the on-screen keyboard etc.), clamped so a keyboard taller
/// than the safe-area inset can never produce a negative padding.
///
/// Pure and platform-independent so it is unit-testable without a browser.
EdgeInsets resolveSafeAreaPadding({
  required EdgeInsets mergedViewPadding,
  required EdgeInsets viewInsets,
}) {
  return (mergedViewPadding - viewInsets).clamp(
    EdgeInsets.zero,
    EdgeInsetsGeometry.infinity,
  ) as EdgeInsets;
}
