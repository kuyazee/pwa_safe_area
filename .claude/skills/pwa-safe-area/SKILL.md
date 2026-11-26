---
name: pwa-safe-area
description: >-
  Fix missing safe-area insets in a Flutter web app opened from the iOS home
  screen. Use when SafeArea leaves content under the notch or home indicator,
  viewport-fit=cover disappears at startup, or taps land at the wrong position.
---

# iOS home-screen safe areas

Follow the package README for the HTML and Dart setup. Flutter can rewrite the
viewport meta tag during startup. On an installed iOS web app, the root
element's dimensions can also differ from the window size.
See [Flutter issue 84833](https://github.com/flutter/flutter/issues/84833).

## Set up the app

1. Copy `example_web/flutter_bootstrap.js` to the app's `web/` folder. Keep
   the viewport setup before Flutter's loader. The bootstrap preserves
   `viewport-fit=cover` and uses the window's width and height for the root
   element when `navigator.standalone` is true.
2. In `web/index.html`, use one viewport tag with `viewport-fit=cover` and the
   home-screen meta tags and styles from the README.
3. Call `setupViewportFit()` after `WidgetsFlutterBinding.ensureInitialized()`
   and before `runApp`. This keeps the viewport directive in place after the
   engine starts. It does nothing on native platforms.
4. Wrap the app builder's child in `PwaSafeArea`. Use `SafeArea` in the
   screens that need padding.

## Check on an iPhone

- Add the app to the home screen and open it from its icon. In Safari Web
  Inspector, check `navigator.standalone` and the content of the viewport tag.
- On a device with a notch or home indicator, compare `safeAreaInsets` with
  `MediaQuery.paddingOf(context)` below the wrapper. The example app displays
  both. A regular tab or a device without a cutout can report zero.
- Rotate the phone, open and close the keyboard, and tap controls near each
  edge. Repeat these checks after changing the Flutter SDK or the bootstrap.
- If the bottom gap looks too large, check whether the screen takes the inset
  twice. A child inside a `SafeArea` usually needs no extra bottom padding.
