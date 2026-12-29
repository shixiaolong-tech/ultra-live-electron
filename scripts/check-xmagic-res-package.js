/** Validate the generated XMagic resource package (targeted dev check). */
const fs = require('fs');
const path = require('path');

const XMAGIC_DIR = path.resolve(__dirname, '..', 'tencent-effect-xmagic');
const OUT_DIRS = [
  path.join(XMAGIC_DIR, 'resources-win'),
  path.join(XMAGIC_DIR, 'resources-mac'),
];
const LEVEL_PANELS = [
  'beauty_template', 'beauty', 'beauty_image', 'beauty_shape', 'lut',
  'beauty_makeup', 'light_makeup', 'motion_2d', 'motion_3d',
];

function fail(msg) {
  console.error(`FAIL ${msg}`);
  process.exitCode = 1;
}

function check(OUT_DIR) {
  const template = JSON.parse(fs.readFileSync(path.join(OUT_DIR, 'template.json'), 'utf8'));

  if (template.version !== 1 || template.level !== 'S1-01') fail('template version/level');
  const panels = Object.keys(template.panels);
  // Panels may be removed, but must keep the level order and never add new ones.
  const expected = LEVEL_PANELS.filter(name => panels.includes(name));
  if (JSON.stringify(panels) !== JSON.stringify(expected)) fail(`panel order: ${panels.join(',')}`);
  if ('makeup' in template.panels) fail('template must not declare makeup (studio makeup)');
  for (const bundle of template.coreBundles) {
    if (!fs.existsSync(path.join(OUT_DIR, bundle))) fail(`missing core bundle: ${bundle}`);
  }

  for (const dir of ['beauty', 'beauty_template']) {
    const iconSubDir = path.join(OUT_DIR, 'beauty_panel', 'panel_icon', dir);
    if (!fs.existsSync(iconSubDir) || fs.readdirSync(iconSubDir).length === 0) {
      fail(`missing builtin panel icons: ${dir}`);
    }
  }

  let items = 0;
  for (const [name, panel] of Object.entries(template.panels)) {
    if (panel === 'builtin') { fail(`panel must be expanded, not builtin: ${name}`); continue; }
    if (!panel.items || !panel.items.length) fail(`empty panel: ${name}`);
    for (const item of panel.items) {
      items += 1;
      if (!item.key || !item.label || !item.label_en) fail(`missing labels: ${JSON.stringify(item)}`);
      const res = item.resPath;
      if (res && !fs.existsSync(path.join(OUT_DIR, res))) fail(`missing resource: ${res}`);
      if (item.icon && !item.icon.startsWith('./') && !item.icon.includes('://')) {
        const icon = path.join(OUT_DIR, 'beauty_panel', 'panel_icon', item.icon);
        if (!fs.existsSync(icon)) fail(`missing icon: ${item.icon}`);
      }
      if ('effValue' in item) fail(`template must not carry effValue: ${item.key}`);
      if (typeof item.icon === 'string' && item.icon.startsWith('./assets/')) {
        fail(`app-layer icon path is not allowed: ${item.icon}`);
      }
    }
  }

  const keys = Object.values(template.panels)
    .filter(p => p !== 'builtin')
    .flatMap(p => p.items.map(i => i.key));
  const duplicates = keys.filter((k, i) => keys.indexOf(k) !== i);
  if (duplicates.length) fail(`duplicate keys: ${[...new Set(duplicates)].join(',')}`);
  if (!keys.includes('EFFECT_LUT_NONE') || !keys.includes('EFFECT_MOTION_2D_NONE') || !keys.includes('EFFECT_MOTION_3D_NONE')) {
    fail('missing none sentinels');
  }

  if (!process.exitCode) {
    console.log(`PASS ${path.basename(OUT_DIR)}: ${panels.length} panels, ${items} items`);
  }
}

OUT_DIRS.forEach(check);
