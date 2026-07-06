import 'package:flutter/material.dart';
import 'package:pwa_safe_area/pwa_safe_area.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Re-assert viewport-fit=cover after the engine rewrites the meta tag.
  // No-op on native, so no kIsWeb guard is needed.
  setupViewportFit();
  runApp(const ExampleApp());
}

/// Demo app that wraps its content in [PwaSafeArea] and shows the live insets.
class ExampleApp extends StatelessWidget {
  /// Creates the example app.
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'pwa_safe_area example',
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange),
      // Merge the CSS safe-area insets into MediaQuery for the whole app.
      builder: (context, child) =>
          PwaSafeArea(child: child ?? const SizedBox.shrink()),
      home: const _HomePage(),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      // Colored bands beyond the safe area make the fix visible on-device.
      backgroundColor: Colors.deepOrange,
      body: SafeArea(
        child: Container(
          color: Theme.of(context).colorScheme.surface,
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('pwa_safe_area', style: TextStyle(fontSize: 24)),
              const SizedBox(height: 16),
              _InsetRow(label: 'MediaQuery top', value: padding.top),
              _InsetRow(label: 'MediaQuery bottom', value: padding.bottom),
              const SizedBox(height: 16),
              StreamBuilder<EdgeInsets>(
                stream: safeAreaInsetsStream,
                initialData: safeAreaInsets,
                builder: (context, snapshot) {
                  final css = snapshot.data ?? EdgeInsets.zero;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _InsetRow(label: 'CSS env top', value: css.top),
                      _InsetRow(label: 'CSS env bottom', value: css.bottom),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InsetRow extends StatelessWidget {
  const _InsetRow({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text('$label: ${value.toStringAsFixed(1)}px'),
    );
  }
}
