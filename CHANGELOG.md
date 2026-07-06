# Changelog

## 0.1.0

Initial release.

- `setupViewportFit()` — re-asserts `viewport-fit=cover` on the viewport meta
  tag and installs a `MutationObserver` to keep re-asserting it after the
  Flutter engine rewrites the tag at boot.
- `safeAreaInsets` / `safeAreaInsetsStream` — read the live CSS
  `env(safe-area-inset-*)` values via a hidden probe element, updating on
  resize / orientation change / visual-viewport resize.
- `PwaSafeArea` widget — merges the CSS insets into `MediaQuery` (per-side max
  vs the engine's `viewPadding`); a pure pass-through on non-web.
- `mergeSafeAreaViewPadding` / `resolveSafeAreaPadding` — the pure merge math,
  exported for testing and advanced use.
- Self-contained web interop via `package:web` + `dart:js_interop`; no-op stubs
  on native platforms (no dependency on `safe_area_insets`).
- `example_web/flutter_bootstrap.js` template and a runnable Flutter web
  example.
