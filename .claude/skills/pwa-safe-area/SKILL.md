---
name: pwa-safe-area
description: >-
  Fix missing iOS safe areas in a Flutter web PWA. Trigger when: iOS PWA safe
  area missing, env(safe-area-inset-*) reads zero, SafeArea does nothing on the
  home-screen web app, notch/home-indicator overlap on web, Flutter web
  viewport-fit=cover dropped, or pointer taps land offset in a standalone iOS
  PWA. Reference: flutter/flutter#84833.
---

# pwa-safe-area

Flutter web breaks iOS safe areas in a home-screen (standalone) PWA two ways:
the engine (1) sizes its view from `documentElement.clientHeight`/`clientWidth`
(ignores `viewport-fit=cover`) and (2) rewrites the viewport meta at boot,
dropping `viewport-fit=cover`, which zeroes every `env(safe-area-inset-*)`.
Result: no safe areas + offset pointer. Fix = three layers; all are required.

## Apply the fix

Use the `pwa_safe_area` package, or copy the pattern.

1. **Bootstrap JS** — `web/flutter_bootstrap.js` (runs before engine boot;
   cannot be done from Dart). Copy `example_web/flutter_bootstrap.js`. It:
   - overrides `document.documentElement.clientHeight`/`clientWidth` getters to
     `window.innerHeight`/`innerWidth`;
   - installs a `MutationObserver` on `document.head` that re-appends
     `, viewport-fit=cover` whenever the meta `content` changes;
   - ends with `{{flutter_js}}` / `{{flutter_build_config}}` /
     `_flutter.loader.load();`.
2. **index.html CSS** — viewport meta must contain `viewport-fit=cover`; add
   `html { height:100vh; width:100vw; overflow:hidden } body { margin:0 }`.
3. **main.dart** — `setupViewportFit();` right after
   `WidgetsFlutterBinding.ensureInitialized()` (no-op on native; Dart backstop
   for the meta re-assert).
4. **Wrap the app** — `MaterialApp(builder: (c, child) => PwaSafeArea(child:
   child ?? const SizedBox.shrink()))`. Merges CSS `env()` insets into
   `MediaQuery` per-side max vs engine `viewPadding`; pure passthrough off web.

## Diagnosis checklist

- **Viewport meta at runtime**: in devtools console,
  `document.querySelector('meta[name=viewport]').content` — must still contain
  `viewport-fit=cover` after boot. If it lost it, the engine rewrote it and the
  observer is missing/not installed.
- **Display mode**: `window.matchMedia('(display-mode: standalone)').matches`
  must be `true` — the bug only bites the home-screen PWA, not a Safari tab.
- **CSS probe values**: a hidden div with `padding: env(safe-area-inset-top)`
  etc., read via `getComputedStyle` — if all zero on a notched device in
  standalone mode, `viewport-fit=cover` is missing (layer 1/2 broken).
- **MediaQuery**: `MediaQuery.paddingOf(context)` should be non-zero at the top
  on a notched device once `PwaSafeArea` is in place.

## Gotchas

- **The engine rewrites the meta late** — a one-shot re-append is not enough; the
  `MutationObserver` is mandatory to win the race.
- **Bootstrap JS is not optional** — `setupViewportFit()` alone runs too late
  (after engine boot) and does not fix view sizing; keep both.
- **`extendBody` / full-screen SafeArea** — if an outer `SafeArea` (or the app
  shell with `extendBody: true`) already consumes the bottom inset, an inner
  scrollable padding by `MediaQuery.paddingOf(...).bottom` double-counts. Take
  the inset once.
- **Per-side max, not replace** — iOS may make the engine report a bogus partial
  inset; merge by `max(css, engine)` per side so neither zero nor a partial
  value wins over the real one.
- **Re-verify after a Flutter upgrade** — layer 1 patches engine boot behavior;
  a new engine could change the rewrite/sizing details.
