# pwa_safe_area

Safe-area insets for Flutter web apps installed to the iOS home screen.

In a standalone iOS PWA, the Flutter engine rewrites the viewport meta tag and
drops `viewport-fit=cover`, so `env(safe-area-inset-*)` reads zero and
`SafeArea` does nothing — content ends up under the notch and home indicator,
and taps can drift out of alignment. See
[flutter/flutter#84833](https://github.com/flutter/flutter/issues/84833).

This package re-asserts `viewport-fit=cover` and merges the real CSS insets
into `MediaQuery`. On native and non-web builds everything is a no-op.

## Install

```yaml
dependencies:
  pwa_safe_area: ^0.1.0
```

The fix has three parts; all are needed.

### 1. `web/flutter_bootstrap.js`

The engine sizes its view and rewrites the meta tag before any Dart runs, so
part of the fix has to be plain JS. Create `web/flutter_bootstrap.js` (this
replaces Flutter's auto-generated bootstrap; the `{{...}}` tokens are filled
in at build time) — or copy
[`example_web/flutter_bootstrap.js`](example_web/flutter_bootstrap.js):

```js
// The engine sizes its view from documentElement.clientHeight/clientWidth,
// which ignore viewport-fit=cover. Point them at the visual viewport.
Object.defineProperty(document.documentElement, 'clientHeight', {
  get: () => window.innerHeight,
});
Object.defineProperty(document.documentElement, 'clientWidth', {
  get: () => window.innerWidth,
});

// The engine rewrites the viewport meta at boot without viewport-fit=cover,
// which zeroes every env(safe-area-inset-*). Re-append it on every change.
(() => {
  const ensureViewportFit = () => {
    const meta = document.querySelector('meta[name=viewport]');
    if (meta && !meta.content.includes('viewport-fit=cover')) {
      meta.content += ', viewport-fit=cover';
    }
  };
  ensureViewportFit();
  new MutationObserver(ensureViewportFit).observe(document.head, {
    subtree: true,
    childList: true,
    attributes: true,
    attributeFilter: ['content'],
  });
})();

{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load();
```

### 2. `web/index.html`

```html
<meta name="viewport"
      content="width=device-width, initial-scale=1.0, viewport-fit=cover">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">

<style>
  html { height: 100vh; width: 100vw; overflow: hidden; }
  body { margin: 0; }
</style>
```

### 3. Dart

```dart
import 'package:flutter/material.dart';
import 'package:pwa_safe_area/pwa_safe_area.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupViewportFit(); // no-op on native
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      builder: (context, child) =>
          PwaSafeArea(child: child ?? const SizedBox.shrink()),
      home: const HomePage(),
    );
  }
}
```

`SafeArea` and `MediaQuery.paddingOf` now see the real insets.

## How it works

`PwaSafeArea` reads the live `env(safe-area-inset-*)` values through a hidden
CSS probe and merges them into `MediaQuery`, taking the per-side maximum of
the CSS insets and the engine's `viewPadding`. The maximum matters: iOS
sometimes makes the engine report a partial inset, and trusting either source
alone silently loses the safe area. `setupViewportFit()` is a Dart backstop
for the meta re-assert; it does not replace the bootstrap JS, which must run
before the engine boots.

Interop uses `package:web` and `dart:js_interop` only — no `dart:html`.
Native builds get no-op stubs rather than throwing, so nothing needs a
`kIsWeb` guard.

## Caveats

- Targets the standalone iOS PWA case. Harmless but useless in a normal
  browser tab, on Android, or on native.
- The bootstrap JS patches engine boot behavior; a future engine could change
  how it sizes the view or rewrites the meta. Re-verify on a device after
  Flutter upgrades.

## License

[MIT](LICENSE)
