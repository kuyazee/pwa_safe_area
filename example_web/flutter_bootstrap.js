// Copy this file to web/flutter_bootstrap.js. The viewport setup must run
// before Flutter's engine starts (flutter/flutter#84833).
(() => {
  // The iOS home-screen viewport can be larger than the root element.
  // Keep normal browser tabs' scrollbars and layout measurements intact.
  if (navigator.standalone === true) {
    Object.defineProperties(document.documentElement, {
      clientHeight: { configurable: true, get: () => window.innerHeight },
      clientWidth: { configurable: true, get: () => window.innerWidth },
    });
  }

  // Flutter can replace the tag or edit its content during startup.
  const ensureViewportFit = () => {
    const meta = document.querySelector('meta[name=viewport]');
    if (!meta) return;
    const directives = meta.content.split(/[,;]/).map(d => d.trim())
      .filter(d => d && !/^viewport-fit\s*=/i.test(d));
    directives.push('viewport-fit=cover');
    const content = directives.join(', ');
    if (meta.content !== content) meta.content = content;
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
