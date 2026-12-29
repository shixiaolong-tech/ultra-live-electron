/**
 * Open-source build of the beauty (xmagic) config.
 *
 * THIS FILE IS THE OPEN-SOURCE REPLACEMENT FOR `beauty.ts`. The publish script
 * (`scripts/publish.js`) renames it to `beauty.ts` when syncing to the public
 * GitHub repo, so the public build never ships the internal license
 * credentials.
 *
 * The ONLY intended differences from the internal `beauty.ts` are:
 *   1. `XmagicLicense` is empty — open-source developers fill in their own.
 *   2. The virtual-background image list keeps only `Blackboard`; the other
 *      background photos are copyrighted assets that must not be exposed.
 *
 * Everything else — exports, logic, and the other resource lists (LUT / makeup
 * / lightMakeup / motion) — MUST stay 1:1 with `beauty.ts`. `scripts/publish.js`
 * runs an export-symbol consistency check that ABORTS the release if the two
 * files diverge on their public API. When you change `beauty.ts`, mirror the
 * change here (except the two items above), or the open-source build breaks.
 */
// eslint-disable-next-line @typescript-eslint/ban-ts-comment
// @ts-ignore
import TRTCXmagicFactory, { TRTCXmagicEffectConstant } from 'trtc-electron-plugin-xmagic';

export {
  TRTCXmagicEffectConstant,
  TRTCXmagicEffectValueType,
  TRTCXmagicEffectCategory,
  default as TRTCXmagicFactory
// eslint-disable-next-line @typescript-eslint/ban-ts-comment
// @ts-ignore
} from 'trtc-electron-plugin-xmagic';

export type TRTCXmagicEffectProperty = {
  category?: any; // TRTCXmagicEffectCategory;
  effKey: string;
  effValue?: string;
  resPath?: string;
  imgPath?: string;
  bgPath?: string;
  label?: string;
}

/**
 * Beauty capability level (aligned with the mobile SDK tiers, e.g. "A1-00" ~
 * "S1-07"). It is the ceiling for the panels declared by the resource
 * package's JSON template.
 */
export const BEAUTY_LEVEL = 'S1-01';

/** Deprecated compatibility export; effect items now come from the template. */
export const customEffectConstant = TRTCXmagicEffectConstant;

type XmagicConfig = {
  libBasePath: string;
  resBasePath: string;
  iconBaseUrl: string;
  template: any;
};

let xmagicTemplate: any = null;
let xmagicIconBaseUrl = '';
let resourceReady = false;
let initPromise: Promise<boolean> | null = null;
let cachedBaselineEffectConstant: any = null;

// Open-source build: fill in your own xmagic license credentials here. Left
// empty on purpose so no internal credential is ever published. When both
// fields are empty, `isBeautyLicenseConfigured()` returns false and the camera
// dialog surfaces a "please enable the Tencent Effect SDK" hint.
export const XmagicLicense = {
  licenseURL: '',
  licenseKey: '',
};

/**
 * Whether the Tencent Effect (xmagic) license is configured. The beauty feature
 * is only usable once a valid `licenseURL` + `licenseKey` pair is filled in
 * `XmagicLicense`. The camera dialog uses this to surface a "please enable the
 * Tencent Effect SDK" hint when the developer left the credentials empty.
 */
export function isBeautyLicenseConfigured(): boolean {
  return Boolean(
    XmagicLicense
    && typeof XmagicLicense.licenseURL === 'string'
    && XmagicLicense.licenseURL.trim() !== ''
    && typeof XmagicLicense.licenseKey === 'string'
    && XmagicLicense.licenseKey.trim() !== '',
  );
}

/**
 * Load the resource package config from the main process and initialize the
 * factory. The library stays IO-free; the app owns download, validation and
 * readiness. Safe to call multiple times.
 */
export function initBeauty(): Promise<boolean> {
  if (initPromise) return initPromise;
  initPromise = (async () => {
    const config: XmagicConfig | null = await window.ipcRenderer.invoke('xmagic-config');
    console.log('[beauty] initBeauty config:', config);
    if (!config) {
      // The production download may finish later; allow a later retry.
      initPromise = null;
      return false;
    }
    TRTCXmagicFactory.init({
      libBasePath: config.libBasePath,
      resBasePath: config.resBasePath,
      iconBaseUrl: config.iconBaseUrl,
      beautyLevel: BEAUTY_LEVEL,
    });
    xmagicTemplate = config.template;
    xmagicIconBaseUrl = config.iconBaseUrl;
    // Cache template labels in the factory for getI18nResource().
    TRTCXmagicFactory.getEffectConstant(xmagicTemplate);
    resourceReady = true;
    return true;
  })().catch((e) => {
    console.warn('[beauty] initBeauty failed:', e);
    initPromise = null;
    return false;
  });
  return initPromise;
}

export function isBeautyResourceReady(): boolean {
  return resourceReady;
}

/** Resolve a resource-package-relative icon path (e.g. 'beauty/none.png'). */
export function getBeautyIconUrl(relativePath: string): string {
  return (xmagicIconBaseUrl || '') + relativePath.replace(/^\/+/, '');
}

/**
 * Prewarm the factory once resources are ready and cache the baseline tree,
 * so the first camera dialog already has a ready-to-ship effectConstant.
 */
export async function prewarmEffectConstant(): Promise<any> {
  if (cachedBaselineEffectConstant) return cachedBaselineEffectConstant;
  const ready = await initBeauty();
  if (!ready) return null;
  cachedBaselineEffectConstant = TRTCXmagicFactory.getEffectConstant(xmagicTemplate);
  return cachedBaselineEffectConstant;
}

/** Stable identity of a beautyTemplate tile (labelKey preferred, key fallback). */
function templateTileKey(tile: any): string {
  return String(tile?.labelKey ?? tile?.key ?? '');
}

/**
 * Restore the two pieces of UI state the library cannot derive from history:
 * the picked beautyTemplate tile identity (persisted per camera by the app),
 * and the filter-only strength of a light makeup preset.
 */
function restoreAppOnlyState(tree: any, history: any[], selectedTemplateKey?: string | null): void {
  if (!tree) return;
  if (selectedTemplateKey && Array.isArray(tree.beautyTemplate?.details)) {
    const hit = tree.beautyTemplate.details.find((tile: any) => templateTileKey(tile) === selectedTemplateKey);
    if (hit) hit.isSelected = true;
  }
  for (const detail of tree.lightMakeup?.details ?? []) {
    if (detail?.extraInfo?.markupLutSupport !== true) continue;
    const match = history.find((h) => h?.makeupLutStrength !== undefined
      && String(h?.effKey ?? '') === String(detail?.effKey ?? '')
      && String(h?.resPath ?? '').endsWith(String(detail?.resKey ?? '')));
    if (match && typeof match.makeupLutStrength === 'number') {
      detail.lutStrength = match.makeupLutStrength;
    }
  }
}

/**
 * Build a per-open effectConstant snapshot for the camera dialog.
 * In edit mode the library back-fills effValue / isSelected by resKey from
 * `historyProperties`; the app only restores template identity / lutStrength.
 * Returns null while the resource package is not ready.
 */
export function buildEffectConstantForCamera(
  historyProperties?: any[],
  selectedTemplateKey?: string | null,
): any {
  if (!resourceReady || !xmagicTemplate) return null;
  const history = historyProperties ?? [];
  const tree = TRTCXmagicFactory.getEffectConstant(xmagicTemplate, history);
  if (history.length > 0) restoreAppOnlyState(tree, history, selectedTemplateKey);
  return tree;
}

/**
 * Expose the plugin's i18n base table (built-in labels + current template
 * labels): `labelKey -> { zh, en }`.
 */
export function getBeautyI18nResource(): Record<string, { zh: string; en: string }> {
  try {
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    const fn = (TRTCXmagicFactory as any).getI18nResource;
    return typeof fn === 'function' ? fn.call(TRTCXmagicFactory) : {};
  } catch {
    return {};
  }
}

/**
 * Whether a beauty property snapshot carries ANY real effect.
 *
 * A property is "effective" only when it has a non-zero strength (`effValue`)
 * OR references a resource (`resPath`, e.g. lut / makeup / motion / segment /
 * lightMakeup). This is NOT the same as "array is non-empty": effectStore's
 * getProperties() intentionally emits explicit clear entries
 * ({ effValue: 0, resPath: '' }) for every unselected point-makeup part (to
 * reset any residual native makeup). So a camera with NO beauty still yields a
 * non-empty snapshot full of pure clears.
 */
// eslint-disable-next-line @typescript-eslint/no-explicit-any
export function hasEffectiveBeautyProperties(properties: readonly any[] | undefined | null): boolean {
  if (!Array.isArray(properties) || properties.length === 0) {
    return false;
  }
  return properties.some((p) => {
    if (!p) return false;
    const val = Number(p.effValue);
    const hasStrength = Number.isFinite(val) && val !== 0;
    const res = typeof p.resPath === 'string' ? p.resPath.trim() : '';
    return hasStrength || res.length > 0;
  });
}
