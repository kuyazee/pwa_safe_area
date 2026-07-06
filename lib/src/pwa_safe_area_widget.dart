import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'insets_merge.dart';
import 'platform/platform.dart' as platform;

/// Merges the CSS `env(safe-area-inset-*)` values into the ambient
/// [MediaQuery] so `SafeArea`, `MediaQuery.paddingOf`, etc. respect the notch
/// and home indicator inside an iOS home-screen (standalone) PWA.
///
/// On every platform except web this is a pure pass-through — the framework
/// already delivers real insets — so it is safe to wrap your app
/// unconditionally.
///
/// Wrap it around your app, typically in [WidgetsApp.builder] /
/// [MaterialApp.builder]:
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) =>
///       PwaSafeArea(child: child ?? const SizedBox.shrink()),
///   home: const HomePage(),
/// );
/// ```
///
/// This must be paired with the bootstrap-JS and CSS layers of the fix (see the
/// package README) — the JS re-asserts `viewport-fit=cover` and fixes the view
/// size before the engine boots, which cannot be done from Dart.
class PwaSafeArea extends StatelessWidget {
  /// Creates a [PwaSafeArea] wrapping [child].
  const PwaSafeArea({required this.child, super.key});

  /// The subtree that receives the safe-area-corrected [MediaQuery].
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;
    return _WebSafeArea(child: child);
  }
}

class _WebSafeArea extends StatelessWidget {
  const _WebSafeArea({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.of(context);
    return StreamBuilder<EdgeInsets>(
      stream: platform.safeAreaInsetsStream(),
      initialData: platform.readSafeAreaInsets(),
      builder: (context, snapshot) {
        final css = snapshot.data ?? platform.readSafeAreaInsets();
        final merged = mergeSafeAreaViewPadding(
          cssInsets: css,
          engineViewPadding: data.viewPadding,
        );
        return MediaQuery(
          data: data.copyWith(
            viewPadding: merged,
            padding: resolveSafeAreaPadding(
              mergedViewPadding: merged,
              viewInsets: data.viewInsets,
            ),
          ),
          child: child,
        );
      },
    );
  }
}
