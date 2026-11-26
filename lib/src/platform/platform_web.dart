import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

web.MutationObserver? _viewportObserver;

/// Keeps one `viewport-fit=cover` directive on the page's viewport meta tag.
///
/// Flutter can replace the tag or rewrite its content during startup. Call
/// this before `runApp`; the bootstrap handles changes before Dart starts.
void setupViewportFit() {
  _ensureViewportFit();
  final head = web.document.head;
  if (head == null || _viewportObserver != null) return;
  final observer = web.MutationObserver(
    (JSArray<web.MutationRecord> records, web.MutationObserver observer) {
      _ensureViewportFit();
    }.toJS,
  );
  observer.observe(
    head,
    web.MutationObserverInit(
      subtree: true,
      childList: true,
      attributes: true,
      attributeFilter: <JSString>['content'.toJS].toJS,
    ),
  );
  _viewportObserver = observer;
}

final _viewportFit = RegExp(r'^viewport-fit\s*=', caseSensitive: false);

void _ensureViewportFit() {
  final meta =
      web.document.querySelector('meta[name=viewport]') as web.HTMLMetaElement?;
  if (meta == null) return;
  final content = [
    for (final entry in meta.content.split(RegExp('[,;]')).map((s) => s.trim()))
      if (entry.isNotEmpty && !_viewportFit.hasMatch(entry)) entry,
    'viewport-fit=cover',
  ].join(', ');
  if (meta.content != content) meta.content = content;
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

/// Reads fresh CSS insets on window resize, orientation change and visual
/// viewport resize while the broadcast stream has listeners.
Stream<EdgeInsets> safeAreaInsetsStream() {
  final existing = _controller;
  if (existing != null) return existing.stream;
  final controller = StreamController<EdgeInsets>.broadcast();
  final listener = ((web.Event event) {
    controller.add(readSafeAreaInsets());
  }).toJS;
  controller.onListen = () {
    web.window.addEventListener('resize', listener);
    web.window.addEventListener('orientationchange', listener);
    web.window.visualViewport?.addEventListener('resize', listener);
  };
  controller.onCancel = () {
    web.window.removeEventListener('resize', listener);
    web.window.removeEventListener('orientationchange', listener);
    web.window.visualViewport?.removeEventListener('resize', listener);
  };
  _controller = controller;
  return controller.stream;
}
