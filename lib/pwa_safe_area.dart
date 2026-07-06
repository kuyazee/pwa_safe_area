/// iOS-PWA safe-area fix for Flutter web.
///
/// Flutter web's engine (a) sizes its view from `documentElement.clientHeight`,
/// which ignores `viewport-fit=cover`, and (b) rewrites the viewport meta tag at
/// boot, dropping `viewport-fit=cover` — which zeroes every
/// `env(safe-area-inset-*)` in an iOS home-screen (standalone) PWA. The result
/// is missing safe areas and pointer-offset bugs (flutter/flutter#84833).
///
/// This library is the Dart layer of a three-layer fix (see the README for the
/// bootstrap-JS and CSS layers):
///
/// * [setupViewportFit] — re-asserts `viewport-fit=cover` on the viewport meta
///   and installs a `MutationObserver` to keep re-asserting it after engine
///   rewrites.
/// * [safeAreaInsets] / [safeAreaInsetsStream] — read the live CSS
///   `env(safe-area-inset-*)` values via a hidden probe element.
/// * [PwaSafeArea] — merges those CSS insets into [MediaQuery] (per-side max vs
///   the engine's `viewPadding`).
///
/// All entry points are safe to call on native platforms, where they are
/// no-ops.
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
