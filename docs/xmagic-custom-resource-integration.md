# 在项目层接入自定义美颜资源

> 适用版本：`trtc-electron-plugin-xmagic@2.1.0-beta.1`，示例工程：`ultra-live-electron`。字段级说明见 [xmagic-resource-package.md](./xmagic-resource-package.md)，库 API 契约见插件仓 `doc/api/api.md`。

## 0. 四个字段

`trtc-electron-plugin-xmagic` 是纯 JS 辅助层，不下载资源、不校验文件系统、不维护就绪状态。项目层由主进程通过 `xmagic-config` IPC 把 4 个值交给渲染进程，`initBeauty()` 调用 `TRTCXmagicFactory.init(...)`，并把 `template` 传给 `getEffectConstant(template, history)`。

| 字段 | 含义 |
| --- | --- |
| `libBasePath` | 原生库（dll/dylib）目录，`getEffectPluginLibPath()` 用它拼平台相对路径 |
| `resBasePath` | 资源根目录：所有效果 `resPath` 的前缀，也是 native 初始化参数 `resPath` 的取值 |
| `iconBaseUrl` | 图标 URL 前缀，所有面板条目的 `icon` 都相对它解析 |
| `template` | `template.json` 解析后的对象，声明面板与条目 |

`getEffectConstant()` 是覆盖式的：实际面板 = `LEVEL_CONFIG[beautyLevel]` 顺序 ∩ `template.panels`，删掉的面板/条目不会重新出现。

---

## 1. S1-01 自定义资源包

### 1.1 目录

```
tencent-effect-xmagic/
  resources-provided/          唯一可编辑输入
    lut.json, motions.json, list.txt
    filters-滤镜/{res,icon}     客户滤镜素材与图标
    motions-动效/{res,icon}    客户动效素材与图标
    panels/                    5 个面板的真实配置（可删面板、删条目）
  resources-win/               生成物（Windows）
  resources-mac/               生成物（macOS）
```

`resources-provided/` 是唯一输入：换素材改清单与 `res|icon`，删面板删 `panels/<name>.json`，删条目改该面板 `items[]`。改完执行 `npm run xmagic:res` **一次生成两个平台目录**，再用 `npm run xmagic:res:check` 同时校验两者。

### 1.2 资源包内容

| 内容 | 说明 |
| --- | --- |
| `LightCore.bundle`、`Light3DPlugin.bundle` | 模型资源，native `createXmagic(resPath)` 必需；`template.coreBundles` 列出；**有平台差异，不能共用** |
| `lut.bundle`、`2d/3dMotionRes.bundle` | 客户美颜素材，由 `resources-provided` 生成 |
| `lightMakeupRes.bundle` | 默认轻美妆素材 |
| `beauty_panel/panel_icon/` | 229 个 UI 图标（5 个子目录），仅供展示，native 不消费 |
| `template.json` | 9 个面板的真实配置，151 个条目 |

`resources-win` 与 `resources-mac` 只在这两个模型 bundle 上不同：生成器分别取 `node_modules/trtc-electron-plugin-xmagic/plugin/XMagic/win/res/` 与 `mac/resources/`；其余素材、图标、`template.json` 共用同一份生成结果。

### 1.3 配置约束

- `template.json` 顶层为 `version`（客户控制资源版本）、`level: "S1-01"`、`iconRoot`、`coreBundles`；`init({ beautyLevel })` 是能力上限，示例工程 `BEAUTY_LEVEL = 'S1-01'`，仅等级配置里的 9 个面板名有效。
- `categoryEnum` 是下发 native 的枚举值；`resPath` 相对 `resBasePath`；`icon` 相对 `iconBaseUrl`；`*_NONE` 哨兵项建议保留。完整字段见 [xmagic-resource-package.md](./xmagic-resource-package.md) §4。
- 资源包外置：安装包只带原生库，客户换资源只换资源包；升级由外部下载器按 `version`/`level` 判定，与 `userData` 目录名无关。

---

## 2. 开发模式

开发页面是 `http://localhost:8080`，资源从工程目录读取，不下载、不写 `userData`。

### 2.1 主进程：获取 4 个字段

`TUILiveKit.main.js`：

```js
const XMAGIC_PACKAGE_ID = 's1-01-v1';
const XMAGIC_DEV_RES_DIR = path.join(app.getAppPath(), 'tencent-effect-xmagic',
  process.platform === 'darwin' ? 'resources-mac' : 'resources-win');
const XMAGIC_PROD_RES_DIR = path.join(app.getPath('userData'), 'xmagic-res', XMAGIC_PACKAGE_ID);

function getXmagicConfig() {
  const resDir = app.isPackaged ? XMAGIC_PROD_RES_DIR : XMAGIC_DEV_RES_DIR;
  const templateFile = path.join(resDir, 'template.json');
  if (!fs.existsSync(templateFile)) return null;
  const template = JSON.parse(fs.readFileSync(templateFile, 'utf8'));
  for (const bundle of template.coreBundles || []) {
    if (!fs.existsSync(path.join(resDir, bundle))) return null;
  }
  const iconDir = path.join(resDir, 'beauty_panel', 'panel_icon');
  return {
    libBasePath: app.isPackaged
      ? app.getAppPath()
      : path.join(app.getAppPath(), 'node_modules', 'trtc-electron-plugin-xmagic'),
    resBasePath: resDir,
    iconBaseUrl: app.isPackaged
      ? pathToFileURL(iconDir).href.replace(/\/$/, '') + '/'
      : 'http://localhost:8080/xmagic-icons/',
    template,
  };
}
ipcMain.handle('xmagic-config', () => getXmagicConfig());
```

| 字段 | 开发态值 |
| --- | --- |
| `libBasePath` | `<appPath>/node_modules/trtc-electron-plugin-xmagic` |
| `resBasePath` | `<appPath>/tencent-effect-xmagic/resources-win`（macOS 为 `resources-mac`） |
| `iconBaseUrl` | `http://localhost:8080/xmagic-icons/` |
| `template` | 上述目录下的 `template.json` 解析结果 |

平台选择统一用 `process.platform`（主进程、`vue.config.js`、生成器、校验器）。`XMAGIC_PACKAGE_ID` 仅打包态使用，与 `template.version`/`level` 无关。就绪检查只看 `template.json` 与 `coreBundles` 是否齐全；缺文件时返回 `null`，美颜禁用。

### 2.2 `vue.config.js`：开发页面找到图标

http 页面加载 `file://` 图标会被 Electron `webSecurity` 拦截，用 devServer 中间件把资源包图标目录挂成 http 路由，并保留 vue-cli 默认的 `public` 静态目录：

```js
devServer: {
  setupMiddlewares(middlewares, devServer) {
    devServer.app.use('/xmagic-icons', require('express').static(
      path.resolve(__dirname, './tencent-effect-xmagic',
        process.platform === 'darwin' ? 'resources-mac' : 'resources-win',
        'beauty_panel', 'panel_icon')
    ));
    return middlewares;
  },
},
```

`iconBaseUrl` 以 `/` 结尾，模板里的 `"icon": "lut_icon/bainen_lf.png"` 被拼成 `http://localhost:8080/xmagic-icons/lut_icon/bainen_lf.png`。改 `vue.config.js` 或 `TUILiveKit.main.js` 后需重启 dev server 与 Electron 主进程。

### 2.3 渲染进程与就绪约束

应用层消费 `xmagic-config`（`src/TUILiveKit/utils/beauty.ts`，省略缓存与重试）：

```ts
import TRTCXmagicFactory from 'trtc-electron-plugin-xmagic';

type XmagicConfig = {
  libBasePath: string;
  resBasePath: string;
  iconBaseUrl: string;
  template: any;
};

let xmagicTemplate: any = null;
let resourceReady = false;

export async function initBeauty(): Promise<boolean> {
  const config: XmagicConfig | null = await window.ipcRenderer.invoke('xmagic-config');
  if (!config) return false;
  TRTCXmagicFactory.init({
    libBasePath: config.libBasePath,
    resBasePath: config.resBasePath,
    iconBaseUrl: config.iconBaseUrl,
    beautyLevel: 'S1-01',
  });
  xmagicTemplate = config.template;
  TRTCXmagicFactory.getEffectConstant(xmagicTemplate);
  resourceReady = true;
  return true;
}

export function isBeautyResourceReady(): boolean {
  return resourceReady;
}

export function buildEffectConstantForCamera(history: any[] = []): any {
  if (!resourceReady) return null;
  return TRTCXmagicFactory.getEffectConstant(xmagicTemplate, history);
}
```

- `src/main.ts` 的 `bootstrap()` 先 `await initBeauty()` 再播种 i18n（`getI18nResource()` 在 `getEffectConstant(template)` 之后才包含模板文案）。
- `initBeauty()` 把 4 个字段传给 `TRTCXmagicFactory.init()`，并调用 `getEffectConstant(template)` 缓存模板标签。
- `resourceReady` 门控 `useVideoEffectManager`：未就绪不会创建 native 插件。native `createXmagic` 失败后不可重试，因此就绪判定必须在 `addPlugin()` 之前。
- 就绪检查不逐文件校验图标与素材，资源包必须**整包**保持完整，图标目录缺失会导致面板图标静默不显示。
- `XmagicLicense` 的 licenseURL/licenseKey 需填有效值。
- 开发阶段若使用 `file:` 本地包依赖，`libBasePath` 指向 `node_modules` 下的包目录；图标仍来自资源包，不来自 npm 包。

---

## 3. 构建包模式

### 3.1 electron-builder 只带原生库

`electron-builder.json5` 关键片段：

```json5
{
  "files": ["dist/**/*", "*.js", "!node_modules"],
  "win": {
    "extraFiles": [
      { "from": "node_modules/trtc-electron-sdk/build/Release/", "to": "./resources", "filter": ["**/*"] },
      { "from": "node_modules/trtc-electron-plugin-xmagic/plugin/XMagic/win/${arch}/platforms/", "to": "./resources/platforms", "filter": ["**/*"] },
      { "from": "node_modules/trtc-electron-plugin-xmagic/plugin/XMagic/win/${arch}/", "to": "./resources/app/plugin/XMagic/win/${arch}/", "filter": ["**/*"] }
    ]
  },
  "mac": {
    "extraFiles": [
      { "from": "node_modules/trtc-electron-plugin-xmagic/plugin/XMagic/mac/", "to": "./Resources/app/plugin/XMagic/mac/", "filter": ["**/*", "!resources/**/*"] }
    ]
  }
}
```

`extraFiles` 只拷 TRTC 与 XMagic 原生库；mac 的 `filter` 排除 `resources/`，保留 `XmagicMac.dylib` 与 frameworks。不打包任何 `.bundle` 资源，`files` 也不包含 `tencent-effect-xmagic/`。

### 3.2 userData 资源要求

外部下载器/安装脚本负责下载、解压、投放（不在本工程实现），把对应平台 `resources-win` 或 `resources-mac` 的内容**原样**放入：

| 平台 | 目录 |
| --- | --- |
| Windows | `%APPDATA%/ultra-live-electron/xmagic-res/s1-01-v1/` |
| macOS | `~/Library/Application Support/ultra-live-electron/xmagic-res/s1-01-v1/` |

目录内必须保持：`template.json` 在根；`coreBundles` 的两个模型 bundle 齐全；其余素材 bundle 与 `beauty_panel/panel_icon/` 的 5 个子目录完整；Win/Mac 投放各自平台包。目录名 `s1-01-v1` 为主进程 `XMAGIC_PACKAGE_ID` 常量，与 `version`/`level` 无关。建议整包替换而非增量覆盖，版本升级、重试、回滚由外部下载器负责。

### 3.3 打包态的 4 个字段

同一个 `getXmagicConfig()` 按 `app.isPackaged` 切换：

| 字段 | 打包态值 |
| --- | --- |
| `libBasePath` | `app.getAppPath()`（`<安装目录>/resources/app`，extraFiles 把 dll 放在其下 `plugin/XMagic/...`） |
| `resBasePath` | `app.getPath('userData')/xmagic-res/s1-01-v1` |
| `iconBaseUrl` | `pathToFileURL(<resDir>/beauty_panel/panel_icon).href.replace(/\/$/, '') + '/'` |
| `template` | 该目录下 `template.json` 的解析结果。 |

与开发态只差 `resDir` 与 `iconBaseUrl`；`template` 读取、就绪检查、IPC 完全一致。缺目录或缺 `coreBundles` 时返回 `null`，美颜禁用。

### 3.4 `file://` 图标路径

打包页面本身是 `file://.../resources/app/dist/index.html`，同源 `file://` 图片在 Electron 默认 `webSecurity` 下可加载，无需注册自定义协议：

```text
iconBaseUrl = file:///C:/Users/<user>/AppData/Roaming/ultra-live-electron/xmagic-res/s1-01-v1/beauty_panel/panel_icon/
icon        = beauty/beauty_whiten_liangbai.png
<img src>   = file:///C:/Users/<user>/AppData/Roaming/ultra-live-electron/xmagic-res/s1-01-v1/beauty_panel/panel_icon/beauty/beauty_whiten_liangbai.png
```

- `pathToFileURL()` 把 `Application Support` 等空格编码为 `%20`，并保证末尾 `/`；库只做 `iconBaseUrl + 相对路径` 拼接。Mac 对应 `~/Library/Application%20Support/ultra-live-electron/xmagic-res/s1-01-v1/beauty_panel/panel_icon/...`。
- 图标只来自 `userData` 资源包；`file:` 本地 npm 依赖方式也不改变图标来源。
- `IntensityRow.vue` / `PickGrid.vue` 的 `@error` 会隐藏加载失败的 `<img>`，排查时先看 `<img src>` 是否为预期 `file://` 路径，再核对文件存在。

### 3.5 运行与排查要点

- 重新出包：`npm run build && npm run build:win64`（或 `build:mac-x64` / `build:mac-arm64`）；旧 `release/` 产物不会自动更新。
- 排查入口：devtools 执行 `await window.ipcRenderer.invoke('xmagic-config')` 核对 4 个字段；`npm run xmagic:res:check` 校验工程内资源包，确认投放的是同一份内容。
- 兼容旧接入（`init(appPath)` + `customEffectConstant`）的 `resPath` 指向 `<appPath>/plugin/XMagic/win/res/`，安装包已不带该目录，打包态会初始化失败；外置资源方案请使用模板模式（本文 4 字段）。

---

## 4. 相关文档

- [xmagic-resource-package.md](./xmagic-resource-package.md)：字段说明、客户替换资源步骤、两态目录与打包配置。
- 插件仓 `doc/api/api.md`、`doc/api/quick-start.md`：库公开 API 与原生参数契约。
