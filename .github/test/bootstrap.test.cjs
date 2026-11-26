const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { test } = require('node:test');
const { runInNewContext } = require('node:vm');

const source = readFileSync('example_web/flutter_bootstrap.js', 'utf8')
  .replace('{{flutter_js}}', '')
  .replace('{{flutter_build_config}}', '');

function boot(standalone, content) {
  const meta = { content };
  const root = { clientHeight: 1, clientWidth: 2 };
  let onChange;
  runInNewContext(source, {
    document: { documentElement: root, querySelector: () => meta, head: {} },
    navigator: { standalone },
    window: { innerHeight: 100, innerWidth: 200 },
    MutationObserver: class {
      constructor(callback) { onChange = callback; }
      observe() {}
    },
    _flutter: { loader: { load() {} } },
  });
  return { root, meta, onChange };
}

test('uses the window size only in an iOS home-screen app', () => {
  const installed = boot(true, '');
  assert.equal(installed.root.clientHeight, 100);
  assert.equal(installed.root.clientWidth, 200);
  for (const flag of [false, undefined]) {
    const tab = boot(flag, '');
    assert.equal(tab.root.clientHeight, 1);
    assert.equal(tab.root.clientWidth, 2);
  }
});

test('repairs conflicting viewport entries before and after engine startup', () => {
  const { meta, onChange } = boot(true, 'width=device-width, VIEWPORT-FIT = auto');
  assert.equal(meta.content, 'width=device-width, viewport-fit=cover');
  meta.content = 'initial-scale=1, viewport-fit=cover, viewport-fit=contain';
  onChange();
  assert.equal(meta.content, 'initial-scale=1, viewport-fit=cover');
});
