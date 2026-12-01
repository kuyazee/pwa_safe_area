# Changelog

## 0.1.1

- Clarify setup for Flutter PWAs opened from the iOS home screen.

## 0.1.0

- Keep `viewport-fit=cover` on the viewport meta tag when the Flutter web
  engine rewrites it. Use the bootstrap before the engine starts and
  `setupViewportFit()` from Dart. Only iOS home-screen apps override the
  viewport dimensions.
- Read CSS safe-area insets with `safeAreaInsets` and receive changes through
  `safeAreaInsetsStream`.
- Use `PwaSafeArea` to merge CSS insets with Flutter's view padding. On native
  builds it passes the child through unchanged.
- Export `mergeSafeAreaViewPadding` and `resolveSafeAreaPadding` for apps that
  need to calculate their own padding.
- Include a Flutter web example that displays the CSS insets and the padding
  available to widgets.
