# LibreTV UI 改版方案：暗色影院质感

## 1. 目标与范围

将全站视觉从「深蓝黑 + 霓虹青/粉」调整为「哑光影院质感」：中性近黑背景、发丝级描边、克制的单一香槟金点缀、更明确的排版层级与留白。功能、交互、数据流、可访问性语义全部保持不变，只改视觉层。

- 默认仍为深色主题；浅色主题同步精修并保留三态切换（浅色 / 深色 / 跟随系统）。
- 覆盖：全局设计令牌、Header、首页（Hero / 搜索 / 结果 / 推荐）、卡片、页脚、设置/历史/详情/确认等浮层、直播页、播放页、关于页。
- 不引入外部字体或图片，保持离线可用与现有构建方式。

## 2. 现状分析（已确认）

- 颜色由 [globals.css](file:///D:/code/study/copy/LibreTV/src/app/globals.css) 的 RGB 三元组 CSS 变量驱动，[tailwind.config.ts](file:///D:/code/study/copy/LibreTV/tailwind.config.ts) 暴露为 `page/surface/card/chip/hover/line/content/muted/faint/accent` 等语义色，改令牌可全站生效。
- 当前深色为深蓝黑 `#0b101a` + 霓虹青 `#00b8e6`，品牌字使用 `brand-gradient`（青→粉），并带蓝色径向光晕（[page.tsx](file:///D:/code/study/copy/LibreTV/src/app/page.tsx#L171-L181)）。
- 卡片普遍使用 `.card` + `hover:scale-[1.02]` + `shadow-md`（[video-card.tsx](file:///D:/code/study/copy/LibreTV/src/components/video-card.tsx#L148)），缩放悬停偏廉价。
- 首页搜索为「输入框 + 贴合右侧的搜索按钮」拼接结构，下拉依赖这一拼接做无缝面板（[page.tsx](file:///D:/code/study/copy/LibreTV/src/app/page.tsx#L202-L280)、[search-history.tsx](file:///D:/code/study/copy/LibreTV/src/components/search-history.tsx#L146-L152)）。
- 推荐区为「电影/剧集 + 胶囊标签」结构（[douban-section.tsx](file:///D:/code/study/copy/LibreTV/src/components/douban-section.tsx#L96-L160)），使用 `bg-accent` 实心胶囊。
- 浮层体系集中在 [drawer.tsx](file:///D:/code/study/copy/LibreTV/src/components/drawer.tsx)、[detail-modal.tsx](file:///D:/code/study/copy/LibreTV/src/components/detail-modal.tsx)、[confirm-dialog.tsx](file:///D:/code/study/copy/LibreTV/src/components/confirm-dialog.tsx)、[dropdown.tsx](file:///D:/code/study/copy/LibreTV/src/components/dropdown.tsx)、[toast.tsx](file:///D:/code/study/copy/LibreTV/src/components/toast.tsx)。
- Toast 目前使用高饱和实心底色（[toast.tsx](file:///D:/code/study/copy/LibreTV/src/components/toast.tsx#L40-L46)），是最明显的「廉价感」来源之一。
- 页面骨架：首页 [page.tsx](file:///D:/code/study/copy/LibreTV/src/app/page.tsx)、直播 [live/page.tsx](file:///D:/code/study/copy/LibreTV/src/app/live/page.tsx)、播放 [watch/page.tsx](file:///D:/code/study/copy/LibreTV/src/app/watch/page.tsx)、关于 [about/page.tsx](file:///D:/code/study/copy/LibreTV/src/app/about/page.tsx)。

## 3. 设计系统规格

### 3.1 色彩令牌

深色（默认，中性近黑 + 香槟金）：

| Token | RGB | 用途 |
| --- | --- | --- |
| `--c-page` | `10 10 12` | 页面底色 #0a0a0c |
| `--c-surface` | `16 16 20` | 页面级面板 |
| `--c-surface-raised` | `21 21 25` | 抽屉 / 弹窗 |
| `--c-card` | `18 18 22` | 卡片 |
| `--c-chip` | `28 28 34` | 输入框 / 次级底色 |
| `--c-hover` | `38 38 46` | 悬停 |
| `--c-line` | `42 42 50` | 描边 |
| `--c-content` | `242 242 243` | 主文本 |
| `--c-muted` | `163 163 173` | 次级文本 |
| `--c-faint` | `138 138 149` | 三级文本（chip 上对比度 ≥ 4.8:1） |
| `--c-accent` | `217 185 139` | 香槟金 #d9b98b |
| `--c-accent-hover` | `231 205 164` | 金色悬停 |
| `--c-on-accent` | `20 20 22` | 金色底上的深色文字 |
| `--c-rating` | `227 191 133` | 评分 |
| `--c-danger` | `226 122 116` | 错误 |
| `--c-success` | `111 199 154` | 成功 |
| `--c-warning` | `224 181 106` | 警告 |
| `--c-info` | `138 167 214` | 信息 |

浅色（暖纸白 + 古铜金）：

| Token | RGB | 说明 |
| --- | --- | --- |
| `--c-page` | `248 247 244` | 暖白 |
| `--c-surface` / raised / card | `255 255 255` | 纯白面板 |
| `--c-chip` | `242 240 235` | 暖灰底 |
| `--c-hover` | `234 231 225` | 悬停 |
| `--c-line` | `227 223 216` | 描边 |
| `--c-content` | `27 27 29` | 主文本 |
| `--c-muted` | `94 94 99` | 次级文本 |
| `--c-faint` | `109 106 99` | 三级文本（≥ 5:1） |
| `--c-accent` | `138 106 60` | 古铜金（白底 ≥ 4.9:1） |
| `--c-accent-hover` | `113 85 48` | |
| `--c-on-accent` | `255 255 255` | 金色底白字 |
| `--c-rating` | `154 111 27` | |
| 语义色 | danger `176 58 52` / success `47 125 81` / warning `154 106 23` / info `63 100 143` | 深一档保证白底对比度 |
| `-solid` | danger `163 49 44` / success `47 107 76` / warning `125 90 43` / info `61 90 133` | 实心底 |

原则：
- 金色仅用于**主操作按钮、品牌字、焦点环、当前导航指示、评分、最高画质**；不使用大面积金色填色。
- 筛选标签的选中态改用**明暗反转**（`bg-content text-page`），避免满屏金色。
- 语义色只用于状态，不参与装饰。

### 3.2 排版

- 字体栈保持不变（系统无衬线），通过字重与字距建立层级。
- 品牌字：`text-[42px] sm:text-[56px] font-semibold tracking-[-0.035em] leading-none`。
- 眉标（eyebrow）：`text-[11px] uppercase tracking-[0.22em] text-faint`。
- 区块标题：`text-lg font-semibold tracking-tight text-content`。
- 正文：`text-sm leading-6`；元信息：`text-xs text-faint`；超小标签：`text-[11px]`。
- 数字统一 `tabular-nums`（画质、时间、进度）。

### 3.3 圆角 / 阴影 / 动效

- 媒体与海报：`rounded-xl`（12px）；卡片 / 面板：`rounded-xl`；弹窗：`rounded-2xl`（16px，移动端底部面板 `rounded-t-2xl`）；按钮 / 输入框：`rounded-lg`；胶囊：`rounded-full`。
- 新增 Tailwind `boxShadow`：
  - `soft`: `0 1px 2px 0 rgb(0 0 0 / 0.04), 0 8px 24px -12px rgb(0 0 0 / 0.28)`
  - `lift`: `0 16px 48px -16px rgb(0 0 0 / 0.55)`
- 移除所有 `hover:scale-[...]`；悬停改为描边 + 背景 + 海报内图轻微缩放（`group-hover:scale-[1.03]`，仅图片、`duration-500`）。
- 过渡统一 `duration-200` 的颜色/描边过渡；全局增加 `prefers-reduced-motion: reduce` 时关闭动画。

### 3.4 基础组件规则（globals.css）

- `body`：深色用 `#0a0a0c` + 顶部极淡暖色径向光晕（`rgba(217,185,139,0.06)`）；浅色同理用古铜色 5%。移除现有蓝黑纵向渐变。
- `.card`：`bg-card border border-line/80 rounded-xl overflow-hidden transition-[border-color,box-shadow,background-color] duration-200`。
- `.btn`：`h-9 rounded-lg px-3.5 text-[13px] font-medium tracking-wide`，焦点环 `ring-accent/35`。
- `.btn-primary`：金色底 + `on-accent` 深色字，悬停 `bg-accent-hover`，按下 `brightness-95`。
- `.btn-ghost`：透明底 + `border border-line`，悬停 `bg-hover text-content`（从「chip 实底」改为「描边幽灵按钮」，降低页面噪音）。
- `.btn-sm`：`h-8 px-2.5 text-xs`。
- `.input`：`h-9 rounded-lg border-line bg-surface`，聚焦 `ring-accent/25 border-accent`。
- `.tag`：`rounded-md px-1.5 py-0.5 text-[11px] tracking-wide`；`.chip` 保持胶囊。
- `brand-gradient`：改用令牌渐变 `linear-gradient(100deg, rgb(var(--c-accent)), rgb(var(--c-accent-hover)))`，两套主题自动适配。
- 新增 `::selection` 金色半透明、`input[type=checkbox] { accent-color: rgb(var(--c-accent)) }`、细滚动条（透明轨道、`line` 色滑块）。

## 4. 改动清单

### 阶段 1：设计令牌与基础设施

1. [globals.css](file:///D:/code/study/copy/LibreTV/src/app/globals.css)
   - 重写 `:root` 与 `.dark` 两组色彩令牌（见 3.1）。
   - 重写 `body` / `.dark body` 背景；替换 `.card`、`.btn*`、`.input`、`.tag`、`.chip`、`.scrollbar-thin`、`.brand-gradient`、`.episode-active`。
   - 新增 `::selection`、checkbox 强调色、`prefers-reduced-motion` 规则。
   - `.live-dot` 保留红色呼吸点，降低发光半径。
2. [tailwind.config.ts](file:///D:/code/study/copy/LibreTV/tailwind.config.ts)
   - 新增 `boxShadow.soft` / `boxShadow.lift`；可选新增 `letterSpacing.tightest`。
3. [layout.tsx](file:///D:/code/study/copy/LibreTV/src/app/layout.tsx)
   - `viewport.themeColor` 改为 `#0a0a0c`。
4. [manifest.ts](file:///D:/code/study/copy/LibreTV/src/app/manifest.ts)
   - `background_color` / `theme_color` 改为 `#0a0a0c`。

### 阶段 2：全局骨架

5. [header.tsx](file:///D:/code/study/copy/LibreTV/src/components/header.tsx)
   - Header：`h-[60px] bg-page/80 backdrop-blur-xl border-b border-line/70`。
   - Logo：图标 `w-7 h-7 rounded-lg ring-1 ring-line/60` + 新增文字标识 `LibreTV`（`text-[15px] font-semibold tracking-[-0.01em]`，`TV` 用 `text-accent`），移动端保留。
   - 导航：`HeaderLink` 改为文字色 + 底部金色指示条（`relative after:absolute after:inset-x-2.5 after:-bottom-px after:h-px after:bg-accent`），激活 `text-content`。
   - 图标按钮：`h-9 w-9 rounded-lg`；移动端折叠菜单行 `rounded-lg`.
   - 顶栏搜索：去掉与下拉拼接的圆角/边框特殊类（见第 7 条），输入框恢复标准 `.input h-9`。
6. [site-footer.tsx](file:///D:/code/study/copy/LibreTV/src/components/site-footer.tsx)
   - `border-t border-line/60 py-8`，文案 `text-[11px] tracking-wide text-faint`，悬停 `text-accent`；更新提示气泡改为 `rounded-lg border-line/70 bg-surface-raised shadow-soft`.

### 阶段 3：首页 / 搜索 / 推荐 / 卡片

7. [search-history.tsx](file:///D:/code/study/copy/LibreTV/src/components/search-history.tsx)
   - 下拉改为独立浮层卡片：`top-[calc(100%+8px)] rounded-xl border border-line bg-surface-raised shadow-lift`，移除 `border-x border-b border-accent` 与 `rounded-b-xl` 的无缝拼接逻辑。
   - 列表项悬停 `bg-hover`；顶部「最近搜索」行与「清空」按钮保留。
8. [page.tsx](file:///D:/code/study/copy/LibreTV/src/app/page.tsx)
   - 删除首屏蓝色径向光晕块（由 body 背景统一承担）。
   - Hero：眉标「免费 · 无广告 · 多源聚合」→ 品牌字（`brand-gradient`，新字号/字距）→ 一句副标题 `text-sm text-muted`；垂直留白 `pt-14 sm:pt-20`。
   - 搜索框：单容器 `h-12 rounded-xl border border-line bg-surface`，聚焦 `border-accent/60 ring-1 ring-accent/20`；右侧主按钮改为**内嵌** `h-10 m-1 rounded-lg btn-primary`，不再拉伸满高、不再拼接。
   - 搜索结果标题：数量信息用 `text-xs text-faint tabular-nums`；失败/停用提示条改为 `rounded-lg border border-line/70 bg-surface/60`。
   - 结果骨架：`rounded-xl border border-line/70 bg-card` 结构对齐真实卡片。
   - `NoSourceGuide`：`rounded-2xl border border-dashed border-line/80 bg-surface/40 p-10`。
9. [douban-section.tsx](file:///D:/code/study/copy/LibreTV/src/components/douban-section.tsx)
   - 新增区块头：左侧 `推荐` 标题 + 数据源副文案；右侧「电影/剧集」分段控件。
   - 分段控件：容器 `rounded-lg border border-line/60 bg-chip/80 p-1`，激活项 `rounded-md bg-surface text-content shadow-sm`。
   - `ChipButton`：`h-8 rounded-full border border-line px-3 text-xs text-muted`，激活 `bg-content text-page border-transparent`；标签行允许横向滚动（`overflow-x-auto scrollbar-none`）。
   - 网格：`gap-x-3 gap-y-5`；骨架同步新圆角。
10. [video-card.tsx](file:///D:/code/study/copy/LibreTV/src/components/video-card.tsx)
    - `AggregatedCard`：移除缩放；`card group`，悬停 `hover:border-accent/35`；展开态 `ring-1 ring-accent/30`。
    - 海报：`w-[104px] sm:w-[116px]`，遮罩减弱；「N 源」徽标改 `rounded-md bg-black/60 backdrop-blur-sm text-[10px] text-white/90`。
    - 元信息：类型/年份改为中性小标签（`bg-chip/70 text-muted`），仅 18+ 用 `danger/10 + danger`。
    - 来源行：`rounded-lg border border-line/60 bg-transparent hover:bg-hover`；最高画质行加左侧金色细条 / 金点；播放图标用 `text-accent`。
    - 底部来源名从胶囊改为纯文本 `text-[11px] text-faint`。
    - `VideoCard` 同步移除缩放。
    - `DoubanCard`：`group`；海报 `rounded-xl ring-1 ring-line/60 overflow-hidden`，图片 `group-hover:scale-[1.03] transition-transform duration-500`；评分徽标 `rounded-md bg-black/55 backdrop-blur-sm text-[10px]`；标题 `text-xs text-muted group-hover:text-content`。
11. [states.tsx](file:///D:/code/study/copy/LibreTV/src/components/states.tsx)
    - 空态 `rounded-2xl border-dashed border-line/80 bg-surface/30`；spinner 焦点色随新 accent。

### 阶段 4：浮层与设置体系

12. [drawer.tsx](file:///D:/code/study/copy/LibreTV/src/components/drawer.tsx)
    - 遮罩 `bg-black/70 backdrop-blur-sm`；面板 `border-l border-line/70 bg-surface-raised`；标题栏 `h-14 px-5`、标题 `text-[15px] font-semibold`；关闭按钮 `h-8 w-8 rounded-lg`.
13. [detail-modal.tsx](file:///D:/code/study/copy/LibreTV/src/components/detail-modal.tsx)
    - 遮罩同抽屉；面板 `rounded-t-2xl sm:rounded-2xl border border-line/70 shadow-lift`。
    - 海报 `rounded-lg ring-1 ring-line/60`；剧集按钮改为 `h-9 rounded-lg border border-line/70 bg-surface text-xs hover:border-accent/50 hover:text-accent`。
14. [confirm-dialog.tsx](file:///D:/code/study/copy/LibreTV/src/components/confirm-dialog.tsx) / [switch-source.tsx](file:///D:/code/study/copy/LibreTV/src/components/switch-source.tsx) / [auth.tsx](file:///D:/code/study/copy/LibreTV/src/components/auth.tsx)
    - 统一 `rounded-2xl border border-line/70 shadow-lift`；遮罩统一 `bg-black/70 backdrop-blur-sm`；危险按钮用 `danger-solid`。
15. [dropdown.tsx](file:///D:/code/study/copy/LibreTV/src/components/dropdown.tsx)
    - 面板 `rounded-xl border-line/70 shadow-lift`；选中项金色文字 + 勾号；悬停 `bg-hover`。
16. [toast.tsx](file:///D:/code/study/copy/LibreTV/src/components/toast.tsx)
    - 改为「中性浮卡 + 状态色标识」：`bg-surface-raised border border-line/70 shadow-lift text-content`，左侧状态色小圆点/图标，操作按钮用 `text-accent underline`。移除高饱和实心底。
17. [settings-shared.tsx](file:///D:/code/study/copy/LibreTV/src/components/settings-shared.tsx)
    - `Switch`：轨道 `h-5 w-9`、滑块 `h-4 w-4`、开启金色；`SectionTitle` 标题加 `tracking-tight`；`SearchInput` 用 `bg-surface`.
18. [source-manager.tsx](file:///D:/code/study/copy/LibreTV/src/components/source-manager.tsx)
    - 只改设置页视觉：Tab 条（约 174–205 行）改为分段控件样式；列表行 `bg-card rounded-lg` → `rounded-xl border border-line/60`；区块容器圆角与描边统一。不改任何设置逻辑。
19. [history-panel.tsx](file:///D:/code/study/copy/LibreTV/src/components/history-panel.tsx)
    - 历史项 `rounded-xl border border-line/60 bg-card hover:border-accent/30`；进度条 `h-0.5 bg-accent`；搜索框改 `.input` 样式。

### 阶段 5：直播 / 播放 / 关于

20. [live/page.tsx](file:///D:/code/study/copy/LibreTV/src/app/live/page.tsx)
    - 播放器容器 `rounded-xl ring-1 ring-line/60`；频道信息条与节目单卡 `rounded-xl border border-line/70 bg-surface`；侧栏 `rounded-xl border border-line/70 bg-surface`，桌面 sticky 偏移与 Header 高度对齐（`top-[76px]`）。
    - 移动端频道 FAB 保持金色，`shadow-lift`；底部抽屉 `rounded-t-2xl`.
21. [live-channel-list.tsx](file:///D:/code/study/copy/LibreTV/src/components/live-channel-list.tsx)
    - 视图切换 / 排序 / 筛选改为紧凑分段控件或幽灵按钮；搜索框 `bg-surface`；行悬停与选中态改用 `bg-hover` + 金色左侧细条；保持虚拟列表与键盘逻辑不变。
22. [live-epg-panel.tsx](file:///D:/code/study/copy/LibreTV/src/components/live-epg-panel.tsx)
    - 正在播出卡片 `rounded-xl border-line/60 bg-card`，进度条金色，标签弱化。
23. [watch/page.tsx](file:///D:/code/study/copy/LibreTV/src/app/watch/page.tsx)
    - 顶栏与全局 Header 对齐（`h-[60px] bg-page/80 backdrop-blur-xl border-b border-line/70`）；播放器 `rounded-xl ring-1 ring-line/60`；剧集侧栏 `rounded-xl border border-line/70 bg-surface`。
    - 操作栏按钮统一新 `.btn-ghost`；复选框移除硬编码 `accent-[#2563eb]`，改用全局 accent。
24. [about/page.tsx](file:///D:/code/study/copy/LibreTV/src/app/about/page.tsx)
    - 文章式排版：`space-y-10`；`h1` 加大字距收紧；`h2` 改为眉标样式；正文 `leading-7`；`code` 用 `rounded bg-chip px-1.5 py-0.5 text-accent`.

## 5. 明确不改的部分

- 所有搜索、聚合、探活、播放、下载、订阅、缓存、IndexedDB 逻辑。
- 组件对外 props、事件、aria 角色与键盘交互。
- 路由结构、构建配置、依赖清单。
- 播放器内部（artplayer）主题不改，仅调整其外层容器圆角。

## 6. 假设与决策

- 主点缀色采用**香槟金**而非冷蓝，以贴合「影院 / 高级感」诉求；若实现后发现与海报内容丰富度冲突，可在阶段 1 结束时就令牌表整体切换为冷蓝（只改两个变量块），不牵动组件。
- 筛选标签选中态用明暗反转（黑白），金色只保留给主 CTA、导航指示、评分、最高画质，避免金色泛滥。
- `.btn-ghost` 从实底 chip 改为描边幽灵按钮；设置页较密集的场景依靠新增描边维持可识别性。
- 不使用网络字体，避免构建期外网依赖与首屏闪动。
- 保持默认深色与现有三态主题切换。

## 7. 验证步骤

1. `npm run typecheck`
2. `npm run lint`
3. `npm run test`
4. `npm run build`
5. `npm run dev` 后在 8080 端口人工/浏览器检查：
   - 桌面 1440×900 与移动 390×844：Header、Hero、搜索下拉、推荐分段控件、标签、海报网格、页脚无溢出、无旧蓝色光晕残留。
   - 深色 / 浅色 / 跟随系统三种切换，检查正文、次级文字、chip 上小字对比度（目标 ≥ 4.5:1）。
   - 首页搜索空态、无源引导；搜索历史下拉浮层与输入框无错位。
   - 打开设置抽屉、观看历史、详情弹窗、确认弹窗、下拉选择、Toast：圆角、描边、阴影、焦点环一致。
   - 直播页（含移动端频道抽屉 / FAB）与播放页顶栏、剧集侧栏、操作栏。
   - 键盘 Tab 焦点在深色与浅色下均可见；`prefers-reduced-motion` 下动画关闭。
