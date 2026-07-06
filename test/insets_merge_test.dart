import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pwa_safe_area/pwa_safe_area.dart';

void main() {
  group('mergeSafeAreaViewPadding', () {
    test('takes the per-side maximum of CSS and engine values', () {
      final merged = mergeSafeAreaViewPadding(
        cssInsets: const EdgeInsets.only(top: 47, bottom: 34),
        engineViewPadding: const EdgeInsets.only(top: 20, left: 10),
      );
      expect(merged.top, 47); // CSS wins
      expect(merged.bottom, 34); // CSS wins (engine reported 0)
      expect(merged.left, 10); // engine wins (CSS reported 0)
      expect(merged.right, 0);
    });

    test('engine partial inset does not shrink a larger CSS inset', () {
      // The exact iOS bug: engine reports a bogus small top inset.
      final merged = mergeSafeAreaViewPadding(
        cssInsets: const EdgeInsets.only(top: 59),
        engineViewPadding: const EdgeInsets.only(top: 8),
      );
      expect(merged.top, 59);
    });

    test('returns zero when both sources are zero', () {
      final merged = mergeSafeAreaViewPadding(
        cssInsets: EdgeInsets.zero,
        engineViewPadding: EdgeInsets.zero,
      );
      expect(merged, EdgeInsets.zero);
    });
  });

  group('resolveSafeAreaPadding', () {
    test('padding equals view padding when there are no view insets', () {
      final padding = resolveSafeAreaPadding(
        mergedViewPadding: const EdgeInsets.only(top: 47, bottom: 34),
        viewInsets: EdgeInsets.zero,
      );
      expect(padding, const EdgeInsets.only(top: 47, bottom: 34));
    });

    test('keyboard taller than inset clamps bottom padding to zero', () {
      final padding = resolveSafeAreaPadding(
        mergedViewPadding: const EdgeInsets.only(top: 47, bottom: 34),
        viewInsets: const EdgeInsets.only(bottom: 300),
      );
      expect(padding.bottom, 0); // clamped, never negative
      expect(padding.top, 47); // unaffected
    });

    test('subtracts view insets per side', () {
      final padding = resolveSafeAreaPadding(
        mergedViewPadding: const EdgeInsets.only(bottom: 34),
        viewInsets: const EdgeInsets.only(bottom: 10),
      );
      expect(padding.bottom, 24);
    });
  });
}
