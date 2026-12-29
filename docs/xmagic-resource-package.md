# XMagic 美颜资源包接入说明（S1-01 示例）

本文说明 `ultra-live-electron` 如何接入客户自有的美颜资源包、如何替换资源、以及 `template.json` 各字段的含义。**本工程不实现 COS 下载、解压与存放**：外部（客户自己的下载器/安装脚本）只需把资源包内容放到约定目录，App 负责读取。

## 1. 两种运行方式

| 方式 | 资源目录（`resBasePath`） | 图标 URL 前缀（`iconBaseUrl`） |
| --- | --- | --- |
| 开发模式（`npm run start`，Windows） | `<工程目录>/tencent-effect-xmagic/resources-win` | `http://localhost:8080/xmagic-icons/`（由 `vue.config.js` 的 devServer 中间件提供） |
| 开发模式（`npm run start`，macOS） | `<工程目录>/tencent-effect-xmagic/resources-mac` | 同上 |
| 构建包运行（`app.isPackaged === true`，Windows） | `%APPDATA%/ultra-live-electron/xmagic-res/s1-01-v1/` | `file://.../xmagic-res/s1-01-v1/beauty_panel/panel_icon/` |
| 构建包运行（`app.isPackaged === true`，macOS） | `~/Library/Application Support/ultra-live-electron/xmagic-res/s1-01-v1/` | 同上（`pathToFileURL` 会把 `Application Support` 的空格编码为 `%20`） |

主进程 `TUILiveKit.main.js` 的 `getXmagicConfig()` 按 `app.isPackaged` 选择目录，读取 `template.json`，检查 `coreBundles` 齐全后把 `libBasePath` / `resBasePath` / `iconBaseUrl` / `template` 通过 `xmagic-config` IPC 交给渲染进程。目录不存在或不完整时返回 `null`，美颜功能禁用（不会以不完整资源启动 native 插件）。

### 外部下载器的唯一契约

把 `tencent-effect-xmagic/resources-win/` 的**内容原样**放到 `%APPDATA%/ultra-live-electron/xmagic-res/s1-01-v1/`；macOS 则把 `resources-mac/` 的内容放到 `~/Library/Application Support/ultra-live-electron/xmagic-res/s1-01-v1/`，保持：

- `template.json` 在根目录；
- `coreBundles` 列出的目录在根目录；
- `beauty_panel/panel_icon/` 及各子目录完整；
- 各素材 `.bundle` 目录完整。

目录名 `s1-01-v1` 是 `TUILiveKit.main.js` 的 `XMAGIC_PACKAGE_ID` 常量，与 `template.json` 的 `version`/`level` 无关。下载、解压、版本切换、失败重试由外部实现；App 只做读取与最小就绪检查。

## 2. 客户如何替换成自己的资源

客户**不需要手写 `template.json`**，它由生成器产出。

1. 替换输入目录 `tencent-effect-xmagic/resources-provided/`：
   - `panels/`（5 个内置面板的真实配置：`beauty_template.json`、`beauty.json`、`beauty_image.json`、`beauty_shape.json`、`beauty_makeup.json`），可编辑/删除某个面板或其中的条目；
   - `lut.json`（滤镜清单：`name.zh/en`、`resourceUri`、`icon`、`sdkParam.effectValue`）；
   - `motions.json`（动效清单：`resourceUri` 中的 `2dMotionRes` / `3dMotionRes` 决定分组）；
   - `list.txt`（人工核对清单：20 滤镜 / 25 个 2D / 15 个 3D）；
   - `filters-滤镜/res|icon`、`motions-动效/res|icon`：实际素材与图标文件。
2. 执行 `npm run xmagic:res`，**一次同时生成** `tencent-effect-xmagic/resources-win/` 与 `resources-mac/`（.bundle 布局 + 图标 + `template.json`）。生成器会把 `panels/` 里的内置面板配置**展开为真实配置**写入两个 `template.json`（不再有 `builtin` 引用），两个目录分别取各自平台的模型资源，客户素材、图标与 `template.json` 共用同一份生成结果。

   > 想删掉某个美颜面板，删 `panels/<name>.json`；想删某个具体条目，删该面板 `items[]` 中的对应对象；改文案/图标/强度同理。删掉的面板与条目不会与库内置 `PANELS` 合并后重新出现。注意 `template.json` 由生成器产出，手工改动会在下次 `xmagic:res` 时被覆盖，请改 `panels/` 与 `resources-provided/` 下的输入。
3. 执行 `npm run xmagic:res:check`，**同时校验两个目录**的面板顺序、条目资源/图标是否存在、`coreBundles`、哨兵项、禁止 `./assets/` 应用层路径等。

生成器按目标目录从 `node_modules/trtc-electron-plugin-xmagic/plugin/XMagic/win/res/`（→ `resources-win`）与 `plugin/XMagic/mac/resources/`（→ `resources-mac`）分别复制 S1-01 必需的两个模型资源（`LightCore.bundle`、`Light3DPlugin.bundle`）、默认轻美妆 `lightMakeupRes.bundle`，并从 `public/assets/beauty_panel/panel_icon/` 复制内置面板图标（`beauty/`、`beauty_template/`）。因此**全部资源与图标都随 `resources-win/` / `resources-mac/` 走**，安装包只带 TRTC 与 XMagic 原生库（`electron-builder.json5` 的 `extraFiles` 不含 `.bundle` 资源）。两个目录除 `LightCore.bundle` 与 `Light3DPlugin.bundle` 使用各自平台的模型资源外，其余素材、图标与 `template.json` 完全一致。

## 3. 资源目录布局

```
resources-win/ 与 resources-mac/（仅模型 bundle 不同）
  LightCore.bundle/          模型资源：引擎核心、内置模板与 mask
  Light3DPlugin.bundle/      模型资源：3D 动效插件
  lut.bundle/                美颜资源：20 张客户滤镜
  2dMotionRes.bundle/<name>/ 美颜资源：25 个 2D 动效，各含 template.json
  3dMotionRes.bundle/<name>/ 美颜资源：15 个 3D 动效
  lightMakeupRes.bundle/     美颜资源：默认轻美妆（客户未选资源时使用）
  beauty_panel/panel_icon/
    lut_icon/                客户滤镜图标
    motions_icon/            客户动效图标
    light_makeup_icon/       默认轻美妆图标
    beauty/                  内置面板图标（美颜/画质/美型/单点美妆/模板"无"图标）
    beauty_template/         内置美颜模板图标
  template.json               桌面规则配置（由生成器产出）
```

`coreBundles` 是 native 初始化（`createXmagic(resPath)`）必需的模型资源；其余 `.bundle` 是逐项下发给 `setEffect` 的美颜素材。资源根只有一个：`init` 的 `resBasePath`，也就是 `buildEffectInitParam()` 返回的 native `resPath`。

## 4. `template.json` 字段说明

### 4.1 顶层

| 字段 | 含义 | 客户是否需要改 |
| --- | --- | --- |
| `version` | 资源版本号，由客户控制，用于下载/缓存判定；库不消费 | 按需 |
| `level` | 目标能力等级（示例 `S1-01`）；库以 `init.beautyLevel` 为硬上限，不读此字段 | 换套餐时 |
| `iconRoot` | 图标目录，目前没有代码消费者，仅为可读性保留 | 否 |
| `coreBundles` | 模型资源清单，主进程据此判断资源包是否就绪 | 否（套餐决定） |
| `panels` | 面板名 → 面板配置，或字符串 `"builtin"` | 由生成器产出 |

### 4.2 `panels`（已展开为真实配置）

`panels` 的 key 必须与 `beauty_level_config.json` 中该等级的面板文件名一致；实际面板 = 等级配置顺序 ∩ `panels`。本示例的 9 个面板**全部是真实配置对象**，没有 `"builtin"` 引用：5 个内置面板来自 `resources-provided/panels/`（美颜模板、美颜、画质、高级美型、单点美妆），4 个客户面板（滤镜、轻美妆、2D/3D 动效）由 `resources-provided` 的清单生成。

展开后可以自由裁剪：删除某个 `items[]` 对象即删除该条目，删除 `panels/` 下某个面板文件即删除整个页签，改 `label`/`icon`/`effKey` 等字段即时生效。库按模板对象生成 `keys`/`details`，**不会**与内置 `PANELS` 做 items 级合并；`_mergeInitProperties` 只把历史属性回填到已存在的节点，也不会复活被删的条目。约束与注意事项见 §4.4。

面板对象字段：

| 字段 | 含义 |
| --- | --- |
| `category` | UI 类目 key，决定输出树的 key 与构建分支（`lut`/`lightMakeup`/`motion`/`makeup`/`beautyTemplate` 等） |
| `categoryEnum` | native 数字枚举 `TRTCXmagicEffectCategory`：`Beauty 0`、`BodyBeauty 1`、`Lut 2`、`Motion 3`、`Segmentation 4`、`Makeup 5`、`AssetData 6`；必须与 `category` 配对，写错 native 不下发 |
| `label` / `label_en` | 内置中英文案，并入 `getI18nResource()` |
| `resPrefixMode` | `slash`（默认，拼资源根时补 `/`）或 `none`（直接拼接） |
| `motionGroup` | 动效子分组 `2d` / `3d` / `hand`，多个动效面板合并进 `motion.details` |
| `items[]` | 条目数组 |

### 4.3 `items[]`

| 字段 | 含义 |
| --- | --- |
| `key` | 生成 `labelKey`（用于 i18n、稳定身份、"无"哨兵）；"无"项需以 `_NONE` 结尾 |
| `label` / `label_en` | 条目中英文案 |
| `effKey` | native 效果键：`lut` / `motion` / `makeup` / `makeup.strength` / `light.makeup` / `video_xxx` / `naught` / `None`；C++ 对 `light.makeup` 有专用分支（轻美妆组合妆） |
| `valueType` | `0 NONE` / `1 ZERO_ONE` / `2 MINUSONE_ONE`，决定滑杆 `minValue`（`undefined` / `0` / `-100`） |
| `resPath` | 相对资源根的素材路径，库补 `resBasePath` 前缀；同时输出相对身份 `resKey` 用于历史回填 |
| `icon` | 相对 `iconBaseUrl` 的图标路径（如 `lut_icon/bainen_lf.png`），**仅供 UI 展示**，native 不消费 |
| `extraInfo` | 能力标记（如轻美妆 `markupLutSupport`），透传给 UI |
| `options[]` / `extraKey` / `extraValue` | 单点美妆色卡（内置面板使用） |
| `effects[]` | 美颜模板：一个 tile 展开为多条 `beautySetting`（内置面板使用） |
| `bgPath` / `segType` | 虚拟背景：客户图片与分割类型（本 S1-01 示例不含虚拟背景面板） |

条目中**不应出现 `effValue`**：它是选中后由 UI 决定的强度，写进配置会被误判为"已应用"。

### 4.4 修改面板配置的约束

- **等级上限**：面板 key 必须在 `LEVEL_CONFIG[beautyLevel]`（本包为 `S1-01` 的 9 个文件名）内，否则被忽略并告警；`beauty.ts` 的 `BEAUTY_LEVEL` 固定 `S1-01`。
- **不要乱改** `category`（决定构建分支与结果树 key）、`categoryEnum`（下发 native 的枚举值）、`resPrefixMode`、`motionGroup`；UI 的交互类型按结果树 key 判断。
- **保留 `*_NONE` 哨兵项**：`PickGrid.vue`/`effectStore.ts` 靠 `labelKey.endsWith('_NONE')` 识别"无/原图"清除入口，删掉可能无法取消选择。
- **已生效效果不会自动清**：删配置不影响 `beautyPropertiesStore` 的历史快照与 native 已下发效果，需要重新应用或清除一次。
- **生成器是权威来源**：`template.json` 每次由 `npm run xmagic:res` 重建，改输入目录而非直接改产物；`xmagic:res:check` 会校验面板顺序（允许删减、不允许越级新增）并拒绝再出现 `"builtin"`。

## 5. 打包与验证

- `npm run build && npm run build:win64`（或 `build:mac-x64` / `build:mac-arm64`）生成安装包；`electron-builder.json5` 只拷原生库与 frameworks，不带 `.bundle` 资源（mac 段用 `!resources/**/*` 排除模型资源目录）。
- 开发态：`/xmagic-icons/` 由 `vue.config.js` 的 `setupMiddlewares` 按平台挂到 `resources-win/` 或 `resources-mac/` 的 `beauty_panel/panel_icon`；改了 `vue.config.js` 或 `TUILiveKit.main.js` 需重启 dev server 与 Electron 主进程。
- 打包态图标是 `file://` URL，页面本身也是 `file://`，无需额外协议注册。
- 排查顺序：先确认资源目录与 `template.json` 就位 → `npm run xmagic:res:check` → devtools 执行 `await window.ipcRenderer.invoke('xmagic-config')` 查看 `resBasePath` / `iconBaseUrl` / `template` → 检查 `<img src>` 是否为预期 URL。

## 6. 本工程不做的事

- 不实现 COS/CDN 下载、解压、断点续传、版本切换、失败重试与回滚；
- 不实现逐文件校验清单（此前已删除 `manifest.json`），只检查 `template.json` 与 `coreBundles`；
- 本次不改动 `trtc-electron-plugin-xmagic` 的对外接口；接口重新设计留作下一大版本。

## 7. 库版本与接入模式

本工程依赖的本地包版本为 `2.1.0-beta.0`，同时支持两种接入模式：

- **模板模式（本工程使用）**：`init({libBasePath, resBasePath, iconBaseUrl, beautyLevel})` + `getEffectConstant(template, history)`，资源与图标全部走按平台选择的 `resources-win/` 或 `resources-mac/`；
- **兼容模式（旧工程）**：`init(appPath)` + mutate `TRTCXmagicEffectConstant` + `getEffectConstant(customEffectConstant, initValue)`，仍按旧布局推导 `resPath` 与原生库路径，未传 `iconBaseUrl` 时图标回到 `./assets/beauty_panel/panel_icon/`。

新接入推荐模板模式；兼容模式仅为已按旧版接入的工程平滑升级，后续大版本会重新设计对外接口。
