// Custom Flutter web bootstrap for the iOS-PWA safe-area fix
// (flutter/flutter#84833). Copy this file into your app's `web/` directory —
// Flutter substitutes the {{...}} tokens at build time, so providing this file
// overrides the auto-generated bootstrap.
//
// This JS MUST run before the engine boots (it cannot be injected from Dart),
// which is why the package ships it as a template instead of a Dart call.

// (1) The engine sizes its view from document.documentElement.clientHeight /
// clientWidth, which ignore viewport-fit=cover and leave the view pushed under
// the status bar / a blank band. Override those getters to the visual-viewport
// size so the Flutter view fills the screen — this also keeps the hit-test grid
// aligned with real pointer coordinates.
Object.defineProperty(document.documentElement, 'clientHeight', {
  get: () => window.innerHeight,
});

Object.defineProperty(document.documentElement, 'clientWidth', {
  get: () => window.innerWidth,
});

// (2) The engine rewrites the viewport meta at boot (and can rewrite it again
// later) WITHOUT viewport-fit=cover, which zeroes every env(safe-area-inset-*)
// in an iOS standalone PWA. Keep re-appending it whenever the tag changes.
// (pwa_safe_area's setupViewportFit() does the same from Dart as a belt-and-
// suspenders backstop, but the observer here wins the boot-time race.)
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
