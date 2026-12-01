const assert = require('node:assert/strict');
const { spawnSync } = require('node:child_process');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { test } = require('node:test');

test('only lossy optimization removes the SVG title and viewBox', (t) => {
    const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'imageoptim-svgo-'));
    t.after(() => fs.rmSync(dir, { recursive: true, force: true }));
    const input = path.join(dir, 'input.svg');
    const output = path.join(dir, 'output.svg');
    const bundle = path.join(__dirname, 'build', 'svgo.js');
    fs.writeFileSync(input, '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10" viewBox="0 0 10 10"><title>Icon</title><!-- waste --><path d="M0 0h10v10z"/></svg>');

    for (const mode of ['0', '1']) {
        const run = spawnSync(process.execPath, [bundle, mode, input, output], { encoding: 'utf8' });
        assert.equal(run.status, 0, run.stderr);
        const optimized = fs.readFileSync(output, 'utf8');
        assert.equal(optimized.includes('<title>Icon</title>'), mode === '0');
        assert.equal(optimized.includes('viewBox="0 0 10 10"'), mode === '0');
        assert.doesNotMatch(optimized, /waste/);
    }
});
