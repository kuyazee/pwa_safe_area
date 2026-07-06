import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// Appends `viewport-fit=cover` to the `<meta name="viewport">` tag if missing
/// and installs a [web.MutationObserver] on `document.head` that re-asserts it
/// whenever the tag changes.
///
/// The Flutter web engine rewrites the viewport meta at boot (and can rewrite
/// it again later) without `viewport-fit=cover`, which zeroes every
/// `env(safe-area-inset-*)` in an iOS standalone PWA. The observer wins that
/// race by re-appending the directive on every mutation. Call once, as early as
/// possible (before/right after `WidgetsFlutterBinding.ensureInitialized`).
void setupViewportFit() {
  _ensureViewportFit();
  final observer = web.MutationObserver(
    (JSArray<web.MutationRecord> records, web.MutationObserver observer) {
      _ensureViewportFit();
    }.toJS,
  );
  final head = web.document.head;
  if (head != null) {
    observer.observe(
      head,
      web.MutationObserverInit(
        subtree: true,
        childList: true,
        attributes: true,
        attributeFilter: <JSString>['content'.toJS].toJS,
      ),
    );
  }
}

void _ensureViewportFit() {
  final meta =
      web.document.querySelector('meta[name=viewport]') as web.HTMLMetaElement?;
  if (meta != null && !meta.content.contains('viewport-fit=cover')) {
    meta.content = '${meta.content}, viewport-fit=cover';
  }
}

web.HTMLDivElement? _probe;

web.HTMLDivElement _ensureProbe() {
  final existing = _probe;
  if (existing != null) return existing;
  final div = web.document.createElement('div') as web.HTMLDivElement;
  div.style
    ..position = 'fixed'
    ..top = '0'
    ..left = '0'
    ..width = '0'
    ..height = '0'
    ..visibility = 'hidden'
    ..pointerEvents = 'none'
    ..setProperty('padding-top', 'env(safe-area-inset-top)')
    ..setProperty('padding-right', 'env(safe-area-inset-right)')
    ..setProperty('padding-bottom', 'env(safe-area-inset-bottom)')
    ..setProperty('padding-left', 'env(safe-area-inset-left)');
  web.document.body?.appendChild(div);
  _probe = div;
  return div;
}

/// Reads the live CSS `env(safe-area-inset-*)` values via a hidden probe
/// element whose padding is set to the four insets, then parsed back out of the
/// computed style. Returns [EdgeInsets.zero] before the body exists.
EdgeInsets readSafeAreaInsets() {
  if (web.document.body == null) return EdgeInsets.zero;
  final probe = _ensureProbe();
  final style = web.window.getComputedStyle(probe);
  double read(String property) => _parsePx(style.getPropertyValue(property));
  return EdgeInsets.only(
    top: read('padding-top'),
    right: read('padding-right'),
    bottom: read('padding-bottom'),
    left: read('padding-left'),
  );
}

double _parsePx(String value) {
  if (value.isEmpty) return 0;
  return double.tryParse(value.replaceAll('px', '').trim()) ?? 0;
}

StreamController<EdgeInsets>? _controller;

/// A broadcast stream of CSS `env(safe-area-inset-*)` updates.
///
/// Emits the current insets on `window` `resize` / `orientationchange` and on
/// `visualViewport` `resize` — the events that change the effective safe area
/// (rotation, split view, URL-bar show/hide). Lazily wired on first listen and
/// kept alive for the app's lifetime.
Stream<EdgeInsets> safeAreaInsetsStream() {
  final existing = _controller;
  if (existing != null) return existing.stream;
  final controller = StreamController<EdgeInsets>.broadcast();
  final listener = ((web.Event event) {
    controller.add(readSafeAreaInsets());
  }).toJS;
  web.window.addEventListener('resize', listener);
  web.window.addEventListener('orientationchange', listener);
  web.window.visualViewport?.addEventListener('resize', listener);
  _controller = controller;
  return controller.stream;
}
