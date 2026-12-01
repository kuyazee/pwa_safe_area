# pwa_safe_area

Fix zero safe-area insets in Flutter PWAs opened from the iOS home screen.

[![pub package](https://img.shields.io/pub/v/pwa_safe_area.svg)](https://pub.dev/packages/pwa_safe_area)
[![Licence: MIT](https://img.shields.io/badge/licence-MIT-blue)](LICENSE)

Flutter can drop `viewport-fit=cover` when its web engine starts. CSS then reports
zero insets. This package restores that setting and passes the insets to
`MediaQuery` so `SafeArea` can keep content clear of the notch and home indicator.

## Quick start

From your Flutter app:

```sh
flutter pub add pwa_safe_area
```

1. Copy [the bootstrap file](example_web/flutter_bootstrap.js) to
   `web/flutter_bootstrap.js`. If you have a custom bootstrap, keep your loader
   and copy the viewport setup above `{{flutter_js}}`. It must run before the
   engine starts.
2. In the `<head>` of `web/index.html`, use these viewport settings and styles.
   Replace any existing viewport tag so there is only one.

   ```html
   <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
   <meta name="apple-mobile-web-app-capable" content="yes">
   <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
   <style>
     html { height: 100vh; width: 100vw; overflow: hidden; }
     body { margin: 0; }
   </style>
   ```

3. Call `setupViewportFit()` before `runApp` and put `PwaSafeArea` in your
   app's builder. Here's a complete app:

   ```dart
   import 'package:flutter/widgets.dart';
   import 'package:pwa_safe_area/pwa_safe_area.dart';

   void main() {
     WidgetsFlutterBinding.ensureInitialized();
     setupViewportFit();
     runApp(WidgetsApp(
       color: const Color(0xff202020),
       builder: (context, _) => const PwaSafeArea(
         child: SafeArea(child: Text('Inside the safe area')),
       ),
     ));
   }
   ```

For an app with a navigator, keep the builder's child:
`builder: (context, child) => PwaSafeArea(child: child ?? const SizedBox.shrink())`.

## Reading the insets

Use `SafeArea` for layout, or read `MediaQuery.paddingOf(context)` below the
wrapper. Each edge gets the larger of the CSS inset and Flutter's view padding.
For the raw CSS values, use `safeAreaInsets` or listen to `safeAreaInsetsStream`
for changes. The [example](example) displays both the CSS and Flutter readings.

## Platforms and limits

- The workaround targets web apps opened from the iOS home screen. A browser tab
  can report zero CSS insets.
- Native builds keep Flutter's own padding. You can use the same wrapper and
  startup call in a shared app.
- After a Flutter upgrade, open the installed web app on an iPhone and check the
  insets and tap positions. The bootstrap depends on how the engine measures
  the viewport. See [Flutter issue 84833](https://github.com/flutter/flutter/issues/84833).

## Contributing

Use the Flutter version in [`.fvmrc`](.fvmrc). From the package directory:

```sh
flutter pub get
(cd example && flutter pub get)
dart format --output=none --set-exit-if-changed lib test example/lib
flutter analyze
flutter test
flutter test --platform chrome test/viewport_web_test.dart
(cd example && flutter build web)
```

For a layout bug, include your iOS and Flutter versions and say whether you
opened the app from the home screen or a browser tab.

## Licence

[MIT](LICENSE)
