@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pwa_safe_area/pwa_safe_area.dart';
import 'package:web/web.dart' as web;

void main() {
  test('restores viewport-fit after the viewport content changes', () async {
    final head = web.document.head!;
    final existing =
        head.querySelector('meta[name=viewport]') as web.HTMLMetaElement?;
    final meta =
        existing ?? (web.document.createElement('meta') as web.HTMLMetaElement);
    final original = meta.content;
    if (existing == null) {
      meta.name = 'viewport';
      head.appendChild(meta);
    }
    addTearDown(() {
      if (existing == null) {
        meta.remove();
      } else {
        meta.content = original;
      }
    });

    meta.content = 'width=device-width';
    setupViewportFit();
    expect(meta.content, 'width=device-width, viewport-fit=cover');

    meta.content = 'width=device-width, initial-scale=1';
    await Future<void>.delayed(Duration.zero);
    expect(meta.content,
        'width=device-width, initial-scale=1, viewport-fit=cover');

    meta.content =
        'width=device-width, viewport-fit=cover, VIEWPORT-FIT = contain';
    await Future<void>.delayed(Duration.zero);
    expect(meta.content, 'width=device-width, viewport-fit=cover');

    meta.content = 'width=device-width, viewport-fit=covering';
    await Future<void>.delayed(Duration.zero);
    expect(meta.content, 'width=device-width, viewport-fit=cover');

    meta.content = '';
    await Future<void>.delayed(Duration.zero);
    expect(meta.content, 'viewport-fit=cover');
  });

  test('resize sends fresh CSS insets to each subscriber', () async {
    final first = safeAreaInsetsStream.first;
    final second = safeAreaInsetsStream.first;
    web.window.dispatchEvent(web.Event('resize'));
    expect(await first, safeAreaInsets);
    expect(await second, safeAreaInsets);
  });
}
