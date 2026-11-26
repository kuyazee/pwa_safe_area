/// Safe-area padding for Flutter web apps opened from the iOS home screen.
///
/// The bootstrap keeps `viewport-fit=cover` in place while Flutter starts.
/// Call [setupViewportFit] before `runApp`, then wrap the app in [PwaSafeArea]
/// to make CSS insets available through [MediaQuery]. See the README for the
/// bootstrap file and HTML setup.
///
/// Use [safeAreaInsets] for a single reading or [safeAreaInsetsStream] to
/// follow changes. Native builds keep Flutter's own safe-area padding.
library;

import 'package:flutter/widgets.dart';

import 'src/platform/platform.dart' as platform;

export 'src/insets_merge.dart'
    show mergeSafeAreaViewPadding, resolveSafeAreaPadding;
export 'src/platform/platform.dart' show setupViewportFit;
export 'src/pwa_safe_area_widget.dart' show PwaSafeArea;

/// The current CSS `env(safe-area-inset-*)` values.
///
/// On web these are read from a hidden probe element's computed style; on every
/// other platform this returns [EdgeInsets.zero] (the framework already
/// delivers real insets, so nothing needs merging).
EdgeInsets get safeAreaInsets => platform.readSafeAreaInsets();

/// A broadcast stream of CSS `env(safe-area-inset-*)` updates, emitted on
/// resize / orientation change / visual-viewport resize.
///
/// On non-web platforms this is an empty stream.
Stream<EdgeInsets> get safeAreaInsetsStream => platform.safeAreaInsetsStream();
