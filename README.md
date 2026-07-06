# pwa_safe_area

Make `env(safe-area-inset-*)` work in a **Flutter web app installed to the iOS
home screen** (a standalone PWA). Re-asserts `viewport-fit=cover` after the
engine drops it, and merges the real CSS safe-area insets into `MediaQuery` so
`SafeArea`, the notch, and the home indicator are respected.

Battle-tested in a shipping iOS PWA. Self-contained (`package:web` +
`dart:js_interop`) — no `dart:html`, no `safe_area_insets` dependency.

## The problem

On an iOS home-screen (standalone) PWA, Flutter web breaks safe areas in two
ways (tracked as [flutter/flutter#84833][issue]):

1. **View sizing.** The engine sizes its view from
   `document.documentElement.clientHeight` / `clientWidth`, which **ignore**
   `viewport-fit=cover`. The Flutter view gets pushed under the status bar or
   leaves a blank band, and the hit-test grid drifts out of alignment with the
   real pointer (taps land in the wrong place).
2. **Zeroed insets.** The engine **rewrites the viewport meta tag at boot**,
   dropping `viewport-fit=cover`. Without that directive iOS reports **zero**
   for every `env(safe-area-inset-*)`, so `MediaQuery.padding` is empty and
   `SafeArea` does nothing — content collides with the notch and the home
   indicator.

Net result: no safe areas plus pointer-offset bugs, specifically inside a
standalone iOS PWA (a normal Safari tab is mostly unaffected).

## The three-layer fix

No single layer is enough; the fix is a stack:

| Layer | Where | What it does |
|------|-------|--------------|
| **1. Bootstrap JS** | `web/flutter_bootstrap.js` | Overrides `clientHeight` / `clientWidth` → `window.innerHeight` / `innerWidth`, **and** installs a `MutationObserver` that re-appends `viewport-fit=cover` every time the engine rewrites the meta. Must run before the engine boots — this is why it is JS, not Dart. |
| **2. CSS** | `web/index.html` | `html { height: 100vh; width: 100vw; overflow: hidden }` — sizes the document to the layout viewport so the getter overrides have a stable basis and overscroll reveals no blank band. |
| **3. Dart** | this package | `PwaSafeArea` reads the live CSS `env()` insets via a hidden probe and merges them into `MediaQuery` (per-side **max** vs the engine's `viewPadding`). `setupViewportFit()` is a belt-and-suspenders Dart backstop for the meta re-assert. |

## Install

```yaml
dependencies:
  pwa_safe_area: ^0.1.0
```

Then apply all three layers.

### Layer 1 — `web/flutter_bootstrap.js`

Create `web/flutter_bootstrap.js` (this **overrides** Flutter's auto-generated
bootstrap; the `{{...}}` tokens are substituted at build time). A ready-to-copy
copy ships in this repo at [`example_web/flutter_bootstrap.js`](example_web/flutter_bootstrap.js):

```js
// (1) The engine sizes its view from documentElement.clientHeight/clientWidth,
// which ignore viewport-fit=cover. Override them to the visual-viewport size so
// the Flutter view fills the screen and the hit-test grid stays aligned.
Object.defineProperty(document.documentElement, 'clientHeight', {
  get: () => window.innerHeight,
});
Object.defineProperty(document.documentElement, 'clientWidth', {
  get: () => window.innerWidth,
});

// (2) The engine rewrites the viewport meta at boot WITHOUT viewport-fit=cover,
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

### Layer 2 — `web/index.html`

Ensure the viewport meta includes `viewport-fit=cover` and add the CSS:

```html
<meta name="viewport"
      content="width=device-width, initial-scale=1.0, viewport-fit=cover">

<!-- iOS home-screen PWA -->
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">

<style>
  html { height: 100vh; width: 100vw; overflow: hidden; }
  body { margin: 0; }
</style>
```

### Layer 3 — Dart

Call `setupViewportFit()` early, and wrap your app in `PwaSafeArea`:

```dart
import 'package:flutter/material.dart';
import 'package:pwa_safe_area/pwa_safe_area.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupViewportFit(); // no-op on native, so no kIsWeb guard needed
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

That's it — `SafeArea`, `MediaQuery.paddingOf`, etc. now see the real insets.

## API

| Symbol | Description |
|--------|-------------|
| `PwaSafeArea({required Widget child})` | Wraps `child`, merging the CSS insets into `MediaQuery`. Pure pass-through on non-web. |
| `void setupViewportFit()` | Re-asserts `viewport-fit=cover` and installs a `MutationObserver`. No-op on native. |
| `EdgeInsets get safeAreaInsets` | The current CSS `env(safe-area-inset-*)` values (`EdgeInsets.zero` on native). |
| `Stream<EdgeInsets> get safeAreaInsetsStream` | Broadcast stream of inset updates on resize / orientation / visual-viewport resize (empty on native). |
| `EdgeInsets mergeSafeAreaViewPadding({cssInsets, engineViewPadding})` | Pure: per-side max of CSS and engine view padding. |
| `EdgeInsets resolveSafeAreaPadding({mergedViewPadding, viewInsets})` | Pure: `viewPadding - viewInsets`, clamped ≥ 0. |

### The merge, precisely

```dart
merged.side  = max(cssInset.side, engineViewPadding.side);       // per side
padding.side = clamp(merged.side - viewInsets.side, 0, ∞);       // per side
```

Taking the per-side **maximum** is deliberate: iOS can make the engine report a
bogus *partial* inset. A package that trusts either source alone silently
disables itself in that case; the max always keeps the safer (larger) value.

## Design notes

- **Self-contained interop.** Uses `package:web` + `dart:js_interop` — the
  modern interop. `dart:html` is deprecated and `dart:js_util` was removed in
  Dart 3.12, so this package depends on neither.
- **No-op stubs on native, never throwing.** Conditional imports give native
  and VM builds a harmless no-op passthrough. This is a deliberate departure
  from `safe_area_insets`, whose native stub throws — a passthrough lets you
  call the API unconditionally without `kIsWeb` guards.

## Limitations

- **iOS home-screen (standalone) PWA focused.** That is the environment where
  `env(safe-area-inset-*)` reads zero under Flutter web; the fix targets it.
  The layers are harmless elsewhere but bring no benefit in a normal browser
  tab, on Android, or on native.
- **Engine-version caveat.** Layer 1 patches engine boot behavior via DOM
  getter overrides and a meta observer. It is robust against the current
  rewrite behavior, but a future Flutter engine that changes how it sizes the
  view or rewrites the meta could shift the details — re-verify on-device after
  a Flutter upgrade.
- **`setupViewportFit()` is not a substitute for layer 1.** The bootstrap JS
  must run before the engine boots; the Dart call is only a late backstop.

## Reference

- Flutter issue: [flutter/flutter#84833][issue]

[issue]: https://github.com/flutter/flutter/issues/84833

## License

MIT © 2026 Zonily Jame Pablo Zamora
