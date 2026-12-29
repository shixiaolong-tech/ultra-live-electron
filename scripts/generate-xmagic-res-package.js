/**
 * Generate the desktop-rule XMagic resource package for dev / CDN publishing.
 *
 * Inputs (all under tencent-effect-xmagic/):
 *   resources-provided/            customer manifests + materials
 *   node_modules/trtc-electron-plugin-xmagic/plugin/XMagic/win/res/           win model bundles
 *   node_modules/trtc-electron-plugin-xmagic/plugin/XMagic/mac/resources/      mac model bundles
 *
 * Output: both tencent-effect-xmagic/resources-win/ and resources-mac/ (gitignored),
 * matching the layout
 * consumed by init({ resBasePath, iconBaseUrl }) and
 * getEffectConstant(template, history).
 */
const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..');
const XMAGIC_DIR = path.join(ROOT, 'tencent-effect-xmagic');
const ASSET_DIR = path.join(XMAGIC_DIR, 'resources-provided');
// Editable source of the builtin panel configs. Customers can delete a panel
// file to remove the whole panel, or edit items to remove individual effects.
const PANEL_SRC_DIR = path.join(ASSET_DIR, 'panels');
// Model bundles are platform-specific: macOS ships them under mac/resources,
// Windows under win/res. Both packages are generated in one run so the two
// directories never drift apart.
const PLUGIN_BASE = path.join(ROOT, 'node_modules', 'trtc-electron-plugin-xmagic', 'plugin', 'XMagic');
// Build-time source of the builtin panel icons; runtime reads them from the
// generated resource packages, never from this directory.
const BUILTIN_ICON_SRC_DIR = path.join(ROOT, 'public', 'assets', 'beauty_panel', 'panel_icon');
const TARGETS = [
  { dir: path.join(XMAGIC_DIR, 'resources-win'), modelDir: path.join(PLUGIN_BASE, 'win', 'res') },
  { dir: path.join(XMAGIC_DIR, 'resources-mac'), modelDir: path.join(PLUGIN_BASE, 'mac', 'resources') },
];
let OUT_DIR = null;
let PLUGIN_RES_DIR = null;

// Customer-controlled resource version and capability level.
const VERSION = 1;
const LEVEL = 'S1-01';
const NONE_ICON = 'beauty/none.png';
// S1-01 only needs the core engine and the 3D plugin; body / segment / hand /
// gender bundles belong to higher tiers and must not bloat the download.
const CORE_BUNDLES = [
  'LightCore.bundle',
  'Light3DPlugin.bundle',
];
const EXTRA_BUNDLES = ['lightMakeupRes.bundle'];
// Icons referenced by the builtin panels (their JSON lives in the plugin dist).
const BUILTIN_ICON_DIRS = ['beauty', 'beauty_template'];
const BUILTIN_PANEL_NAMES = ['beauty_template', 'beauty', 'beauty_image', 'beauty_shape', 'beauty_makeup'];
// Keep in sync with beauty_level_config.json's S1-01 order.
const PANEL_ORDER = [
  'beauty_template', 'beauty', 'beauty_image', 'beauty_shape', 'lut',
  'beauty_makeup', 'light_makeup', 'motion_2d', 'motion_3d',
];

function readJson(file) {
  return JSON.parse(fs.readFileSync(file, 'utf8'));
}

function ensureDir(dir) {
  fs.mkdirSync(dir, { recursive: true });
}

function copyDir(src, dst) {
  if (!fs.existsSync(src)) throw new Error(`missing input: ${src}`);
  ensureDir(path.dirname(dst));
  fs.cpSync(src, dst, { recursive: true, force: true });
}

function copyFile(src, dst) {
  if (!fs.existsSync(src)) throw new Error(`missing input: ${src}`);
  ensureDir(path.dirname(dst));
  fs.copyFileSync(src, dst);
}

function stableKey(prefix, name) {
  return `${prefix}_${String(name).replace(/[^a-zA-Z0-9]+/g, '_').replace(/^_+|_+$/g, '').toUpperCase()}`;
}

function verifyListTxt() {
  const lines = fs.readFileSync(path.join(ASSET_DIR, 'list.txt'), 'utf8').split(/\r?\n/);
  let section = '';
  const counts = { filters: 0, '2d': 0, '3d': 0 };
  for (const line of lines) {
    if (line.includes('--------Filters')) { section = 'filters'; continue; }
    if (line.includes('------ 2D')) { section = '2d'; continue; }
    if (line.includes('------ 3D')) { section = '3d'; continue; }
    if (!section || !line.trim() || /^[- ]/.test(line)) continue;
    const parts = line.trim().split(/\s{2,}/);
    if (parts.length < 3 || parts[0] === 'Name') continue;
    counts[section] += 1;
  }
  if (counts.filters !== 20 || counts['2d'] !== 25 || counts['3d'] !== 15) {
    throw new Error(`list.txt catalog mismatch: ${JSON.stringify(counts)}`);
  }
  return counts;
}

function buildLutItems() {
  const lut = readJson(path.join(ASSET_DIR, 'lut.json'));
  const items = [];
  const resources = lut.propertyList.filter(p => p.resourceUri);
  if (resources.length !== 20) throw new Error(`expected 20 LUT resources, got ${resources.length}`);
  items.push({
    key: 'EFFECT_LUT_NONE', label: '无', label_en: 'None', effKey: 'lut',
    valueType: 0, resPath: '', icon: NONE_ICON,
  });
  for (const p of resources) {
    const file = path.basename(p.resourceUri);
    copyFile(path.join(ASSET_DIR, 'filters-滤镜', 'res', file), path.join(OUT_DIR, 'lut.bundle', file));
    const iconFile = path.basename(p.icon);
    copyFile(path.join(ASSET_DIR, 'filters-滤镜', 'icon', iconFile),
      path.join(OUT_DIR, 'beauty_panel', 'panel_icon', 'lut_icon', iconFile));
    items.push({
      key: stableKey('LUT', file.replace(/\.png$/i, '').replace(/_lf$/i, '')),
      label: p.name.zh, label_en: p.name.en,
      effKey: 'lut', valueType: 1,
      resPath: `lut.bundle/${file}`,
      icon: `lut_icon/${iconFile}`,
    });
  }
  return items;
}

function buildMotionPanels() {
  const motions = readJson(path.join(ASSET_DIR, 'motions.json'));
  const entries = motions.propertyList.flatMap(g => g.propertyList || []).filter(p => p.resourceUri);
  const panels = { motion_2d: [], motion_3d: [] };
  for (const key of Object.keys(panels)) {
    const group = key === 'motion_2d' ? '2d' : '3d';
    panels[key].push({
      key: `EFFECT_MOTION_${group.toUpperCase()}_NONE`, label: '无', label_en: 'None',
      effKey: 'naught', valueType: 0, resPath: 'LightCore.bundle/template.json', icon: NONE_ICON,
    });
  }
  const counts = { '2d': 0, '3d': 0 };
  for (const p of entries) {
    const uri = p.resourceUri;
    const group = uri.includes('/2dMotionRes/') ? '2d' : uri.includes('/3dMotionRes/') ? '3d' : null;
    if (!group) throw new Error(`unrecognized motion resourceUri: ${uri}`);
    const name = path.basename(uri);
    const bundle = `${group}MotionRes.bundle`;
    copyDir(path.join(ASSET_DIR, 'motions-动效', 'res', name), path.join(OUT_DIR, bundle, name));
    if (!fs.existsSync(path.join(OUT_DIR, bundle, name, 'template.json'))) {
      throw new Error(`missing template.json for motion: ${name}`);
    }
    const iconFile = path.basename(p.icon);
    copyFile(path.join(ASSET_DIR, 'motions-动效', 'icon', iconFile),
      path.join(OUT_DIR, 'beauty_panel', 'panel_icon', 'motions_icon', iconFile));
    panels[`motion_${group}`].push({
      key: stableKey('MOTION', name.replace(/^video_/i, '')),
      label: p.name.zh, label_en: p.name.en,
      effKey: name, valueType: 0,
      resPath: `${bundle}/${name}/template.json`,
      icon: `motions_icon/${iconFile}`,
    });
    counts[group] += 1;
  }
  if (counts['2d'] !== 25 || counts['3d'] !== 15) {
    throw new Error(`motion counts mismatch: ${JSON.stringify(counts)}`);
  }
  return panels;
}

function buildLightMakeupPanel() {
  const bundle = 'lightMakeupRes.bundle';
  for (const name of ['light_baixi', 'light_danyan']) {
    const iconFile = `${name}.png`;
    copyFile(path.join(BUILTIN_ICON_SRC_DIR, 'light_makeup_icon', iconFile),
      path.join(OUT_DIR, 'beauty_panel', 'panel_icon', 'light_makeup_icon', iconFile));
  }
  return {
    category: 'lightMakeup', categoryEnum: 5,
    label: '轻美妆', label_en: 'Light Makeup', resPrefixMode: 'slash',
    items: [
      { key: 'EFFECT_LIGHT_MAKEUP_NONE', label: '无', label_en: 'None', effKey: 'None', valueType: 0, resPath: 'LightCore.bundle/template.json', icon: NONE_ICON },
      { key: 'LIGHT_MAKEUP_BAIXI', label: '白皙', label_en: 'Fair', effKey: 'light.makeup', valueType: 1, resPath: `${bundle}/light_baixi`, icon: 'light_makeup_icon/light_baixi.png', extraInfo: { markupLutSupport: true } },
      { key: 'LIGHT_MAKEUP_DANYAN', label: '淡颜', label_en: 'Light', effKey: 'light.makeup', valueType: 1, resPath: `${bundle}/light_danyan`, icon: 'light_makeup_icon/light_danyan.png', extraInfo: { markupLutSupport: false } },
    ],
  };
}

function copyBundles() {
  for (const bundle of [...CORE_BUNDLES, ...EXTRA_BUNDLES]) {
    copyDir(path.join(PLUGIN_RES_DIR, bundle), path.join(OUT_DIR, bundle));
  }
}

function copyBuiltinIcons() {
  for (const dir of BUILTIN_ICON_DIRS) {
    copyDir(path.join(BUILTIN_ICON_SRC_DIR, dir),
      path.join(OUT_DIR, 'beauty_panel', 'panel_icon', dir));
  }
}

function loadBuiltinPanels() {
  const panels = {};
  for (const name of BUILTIN_PANEL_NAMES) {
    const file = path.join(PANEL_SRC_DIR, `${name}.json`);
    if (fs.existsSync(file)) panels[name] = readJson(file);
  }
  return panels;
}

function buildTemplate(lutItems, motionPanels, lightMakeupPanel) {
  const available = {
    ...loadBuiltinPanels(),
    lut: {
      category: 'lut', categoryEnum: 2, label: '滤镜', label_en: 'Filters',
      resPrefixMode: 'slash', items: lutItems,
    },
    light_makeup: lightMakeupPanel,
    motion_2d: {
      category: 'motion', categoryEnum: 3, label: '2D动效', label_en: '2D Motion',
      motionGroup: '2d', resPrefixMode: 'slash', items: motionPanels.motion_2d,
    },
    motion_3d: {
      category: 'motion', categoryEnum: 3, label: '3D动效', label_en: '3D Motion',
      motionGroup: '3d', resPrefixMode: 'slash', items: motionPanels.motion_3d,
    },
  };
  const panels = {};
  for (const name of PANEL_ORDER) {
    if (available[name]) panels[name] = available[name];
  }
  return {
    version: VERSION,
    level: LEVEL,
    iconRoot: 'beauty_panel/panel_icon',
    coreBundles: CORE_BUNDLES,
    panels,
  };
}

function main() {
  for (const target of TARGETS) {
    if (path.dirname(target.dir) !== XMAGIC_DIR) {
      throw new Error(`unsafe output path: ${target.dir}`);
    }
  }
  verifyListTxt();

  for (const target of TARGETS) {
    OUT_DIR = target.dir;
    PLUGIN_RES_DIR = target.modelDir;
    fs.rmSync(OUT_DIR, { recursive: true, force: true });
    ensureDir(OUT_DIR);

    copyBundles();
    copyBuiltinIcons();
    const lutItems = buildLutItems();
    const motionPanels = buildMotionPanels();
    const lightMakeupPanel = buildLightMakeupPanel();
    const template = buildTemplate(lutItems, motionPanels, lightMakeupPanel);
    fs.writeFileSync(path.join(OUT_DIR, 'template.json'), `${JSON.stringify(template, null, 2)}\n`);
    console.log(`[xmagic-res] package: ${path.basename(OUT_DIR)} (models: ${path.basename(PLUGIN_RES_DIR)})`);
    console.log(`[xmagic-res] panels: ${Object.keys(template.panels).join(', ')}`);
    console.log(`[xmagic-res] items: lut=${lutItems.length}, 2d=${motionPanels.motion_2d.length}, 3d=${motionPanels.motion_3d.length}, lightMakeup=${lightMakeupPanel.items.length}`);
  }
}

main();
