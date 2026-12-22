# 我的专辑墙 · Album Wall

**把专辑封面铺满整块屏幕的本地音乐播放器。** 没有歌单，没有随机播放，只有一张专辑接着一张专辑，从头听到尾。

**[▶ 在线体验（打开就能滑、能听，不用装东西）](https://quu-hqy.github.io/album-wall/)** · **[⬇ 下载 Windows exe / Android APK](https://github.com/Quu-hqy/album-wall/releases/latest)** · [English](README.en.md)

![滑动封面墙、点开专辑、歌词与曲目](docs/demo.gif)

上面这段动图里的 8 张专辑，封面是代码画的，旋律是代码算的：不导入任何文件，打开就有一个能滑、能播的专辑墙。

## 为什么会有这个东西

用 PotPlayer 听本地音乐的时候，歌词和封面永远只是附属品：一个角落、一行小字、一张缩略图。可如果听的是专辑，封面和歌词本来就该是整块屏幕。

于是有了这个播放器：超大专辑名、可以横着滑的封面墙、整屏大字歌词，剩下的全部留白。界面与实现由 Claude 协作完成。

## 长什么样

首页是一面封面墙，背后是从当前封面里取的平均色做的光晕，切专辑时整屏颜色跟着变。电脑上用滚轮一格一张，手机上左右滑。

![首页封面墙](docs/screenshot-wall.png)

![专辑列表](docs/screenshot-albums.png)

点开封面后只剩一颗播放键和一条细线：封面上移、专辑名放大，右上角两个字切「词」和「曲目」，两者都是同样的大字排版。播放键两边是圆形的上一首 / 下一首按钮。

<p align="center">
  <img src="docs/screenshot-player.png" width="360" alt="播放页">
</p>

## 三个入口

| 平台 | 形态 | 文件 |
| --- | --- | --- |
| Windows | 100 KB 的单文件 exe，双击即用，界面交给系统里的浏览器渲染 | [`windows/AlbumWall-1.2.exe`](windows/AlbumWall-1.2.exe) |
| 任意桌面系统 | 单文件网页版，用浏览器打开就是同一个界面；也可以直接看[线上版](https://quu-hqy.github.io/album-wall/) | [`index.html`](index.html) |
| Android | APK，WebView 壳 + 前台服务（包名 `com.album.wall`，120Hz 渲染优化 + 封面 / 通知栏信息优化） | [`android/AlbumWall-1.2.1.apk`](android/AlbumWall-1.2.1.apk) |

三者跑的是同一套界面逻辑。exe 里不含浏览器内核，页面是内嵌在程序里的，运行时释放出来交给系统浏览器，所以只有 100 KB。

exe 和 APK 都在 [Releases](https://github.com/Quu-hqy/album-wall/releases/latest) 里，点头像旁边的 `Download` 就能拿。

## 怎么用

1. **Windows**：下载 `AlbumWall-1.2.exe`，双击运行。
2. **网页版 / 其他系统**：下载 `index.html` 双击用浏览器打开，或者直接开[线上版](https://quu-hqy.github.io/album-wall/)。
3. **Android**：安装 APK → 「扫描本地音乐」读取系统媒体库；长按按钮可以用系统文件选择器指定文件夹。
4. 打开后右上角「导入文件夹」，选一个装满专辑的文件夹，或者直接把文件夹拖进窗口。

什么都不导入也能玩：首次打开自带 8 张示例专辑（封面是代码画的，旋律是算出来的），用来先看效果。

### 操作

| 操作 | 电脑 | 手机 |
| --- | --- | --- |
| 切专辑 | 滚轮一格，或 ← → | 左右滑动封面 |
| 切歌 | 播放页滚轮一格，或 ← → | 播放页左右滑动 |
| 播放 / 暂停 | 空格，或点播放键 | 点播放键 |
| 歌词 / 曲目 | `L` / `T`，或右上角两个按钮 | 右上角两个按钮 |
| 返回 | `Esc` | 左上角 ×，或系统返回键 |

滚轮是有方向的：在首页一格换一张专辑，进了播放页一格换一首歌；光标落在歌词或曲目列表里时，滚轮照常滚动列表，不会误切歌。

## 功能取舍

有些东西是故意不做的：

1. **没有单曲循环，也没有随机播放。** 顺序像磁带的 A 面 B 面：一首接一首往下走，一面放完，回到开头停下，不会自作主张跳进下一张专辑。
2. **没有歌单。** 专辑是唯一的组织单位，想听什么就翻到那张封面。
3. **不做在线、不刮削、不改文件。** 只读本地音乐，不上传，也不往你的标签里写任何东西。

## 它是怎么读你的歌的

- **标签**：MP3 读 ID3（TALB / TRCK / TPOS / USLT / APIC），M4A 读 `moov → ilst`（含 `disk`、`covr`），FLAC 读 Vorbis Comment 与 PICTURE 块
- **分组**：按专辑标签分组，没有标签时退回文件夹名；组内按碟号、曲序号排序，缺曲序时按文件名自然排序
- **封面**：优先标签内嵌图，其次同目录里以 `cover` / `folder` / `front` / `album` / `artwork` 开头的图片，再退到同目录第一张图；都没有就按专辑名现画一张
- **歌词**：先找同名 `.lrc`，再退到标签里的内嵌歌词；支持多时间戳、`[offset:]` 和 `<mm:ss>` 行内时间
- **光晕**：取封面平均色（带饱和度加权），写进 CSS 变量，切专辑时渐变过渡
- **时长**：导入时用隐藏的 `audio` 并发预读 metadata，补齐列表里的时长
- **安卓**：通过原生桥 `LocalMusic` 扫描系统媒体库、取封面主色，并把播放状态同步到通知栏与锁屏（副标题写成「艺人 - 专辑」，封面取当前专辑封面，加载失败会依次换同专辑其他封面再退回程序绘制），通知栏按钮回落到页面执行

整个播放器是一个 HTML 文件：没有构建、没有依赖、没有框架。封面墙用 scroll-snap，打开动画用 Web Animations API，歌词同步在 `requestAnimationFrame` 里对 `currentTime` 做线性定位。

## 已知问题

- **通知栏目前是原生三键（上一首 / 播放 / 下一首），还没有「词」和「✕」**：按钮数量与图标定义在原生 Java 层（`PlaybackService.java`，编进 `classes.dex`），只换网页资源加不出来。页面侧已经备好：仓库里的 [`android/assets/index.html`](android/assets/index.html) 额外支持 `window.__playerCmd('lyr')`（打开播放页并切到歌词，不打断正在进行的播放）和 `window.__playerCmd('close')`（收起播放页并暂停）；APK 里的页面是未加这两条指令的原始版本。下次本地编译安卓壳时：在 `PlaybackService.buildNotification()` 里补第 0 颗「词」（PendingIntent 发指令 `lyr` 给页面）和第 4 颗「✕」（`PendingIntent` 触发 `stopForeground(true); stopSelf()` 并给页面发 `close` 或 `pause`），`MediaSession` 的 `setShowActionsInCompactView(1, 2, 3)` 保持折叠态显示中间三颗，再把仓库版页面打进 APK 即可。
- **安卓后台播放偶发卡顿**：v1.1.1 换了播放路径、v1.2 又做了一轮渲染减负（见更新记录），能压住大部分怀疑来自 Web Audio 与逐帧动画的卡顿，但不保证在所有机型上都消失。仓库里放了从 APK 提取的 [`android/assets/index.html`](android/assets/index.html)，界面逻辑可以直接改了再装回去调试；壳工程暂未开源。
- **exe 把内置页面释放到临时目录再打开**，所以它自己改不了界面：想换样式要改 `index.html`，或者重新打包一个 exe。它内置的页面已经同步到 v1.2（和根目录的 `index.html` 是同一份）；但安卓端特有的 120Hz 渲染优化（交替光晕、高刷降频写入 DOM 等）只在 `android/assets/index.html` 里，不在 exe 里。
- **网页版不保存导入的音乐**，每次打开都要重新选一次文件夹。浏览器的文件访问权限是会话级的，这是刻意的取舍：不落盘、不建索引、不写数据库。
- **网页版的解码能力取决于浏览器**。mp3 / m4a / flac / wav 一般没问题，其他格式能不能放，看浏览器给不给面子。

## 目录

```
windows/AlbumWall-1.2.exe     Windows 可执行版（100 KB，内置 v1.2 页面）
index.html                    同一套界面的源码，也是网页版
android/AlbumWall-1.2.1.apk   安卓安装包（120Hz 渲染 + 封面 / 通知栏信息优化）
android/assets/index.html     安卓端页面源文件（APK 内页面 + 预留的通知栏 lyr / close 指令）
docs/demo.gif                 顶部那段 10 秒演示动图
docs/                         截图
```

## 更新记录

**2026-12-22 · 安卓 v1.2.1（封面回退与通知栏信息优化）**

壳（`classes.dex`、`AndroidManifest.xml`）与 v1.2 一致，只换了 `assets/index.html`（84,338 → 87,284 字节）：

- **封面多候选重试**：封面加载失败时，先依次尝试同一张专辑下其他曲目的不同封面 URL，全部失败才退回程序绘制的默认封面；换封面后同步刷新封面墙、专辑列表与播放页里的同一张专辑，避免封面空白或通知栏没图
- **默认封面重画**：画布 640 → 480，去掉逐像素噪点、加三层同心「唱片纹理」；长标题自动折两行并缩字号，仍放不下加省略号，艺人名超宽自动截断
- **通知栏 / 锁屏副标题**：`LocalMusic.state()` 的 `artist` 改成「艺人 - 专辑」（例如 `陶喆 - 陶喆同名专辑`），配合封面路径，通知栏显示专辑封面 + 歌名 + 艺人·专辑
- **五键通知栏待壳编译**：通知栏按钮写在原生 `PlaybackService.java` 里，本次壳未重编，「词 / 上一首 / 播放 / 下一首 / ✕」尚未生效，具体改法见「已知问题」；仓库版 `android/assets/index.html` 已预留 `__playerCmd('lyr')` 与 `__playerCmd('close')` 两条指令供下次编译直接调用
- 版本说明：包内 versionName 仍是 1.1（壳未重新编译），文件名 `AlbumWall-1.2.1.apk` 与 tag `v1.2.1` 用来区分

**2026-12-20 · v1.2（播放页按键重做 + 安卓 120Hz 渲染优化）**

首页和播放页的按钮统一换成胶囊 / 圆形样式，安卓端页面针对高刷屏做了一轮渲染减负：

- **播放页按键重做**：播放键两侧的「上一首 / 下一首」从纯文字换成圆形图标按钮；「专辑列表」「导入文件夹」改成胶囊按钮，底部「或者选择多个文件」改成「选择多个文件」；隐藏滚动条（`overflow: hidden`），整页不再被拖出黑边
- **字体**：桌面端字体栈改为 Inter / Segoe UI / 苹方 / 微软雅黑；安卓端把 Inter 四档字重（400 / 500 / 600 / 700）直接打进 APK，离线也不掉字
- **光晕改双缓冲（仅安卓端）**：去掉根元素上 `--gr / --gg / --gb` 的 CSS 变量过渡（自定义属性变化会带动整屏重绘），改成 `.spot` 与 `.spot-alt` 两层光晕交替淡入，只动 `opacity`，走合成层
- **去掉高开销滤镜（仅安卓端）**：光晕不再用 `filter: blur(34px)`，换成三层径向渐变；圆形按钮和 toast 去掉 `backdrop-filter`
- **合成层与隔离（仅安卓端）**：封面、卡片、光晕加 `translateZ(0)`、`will-change`、`backface-visibility: hidden`，卡片再用 `contain: layout style paint` 隔离重排范围；专辑列表与曲目列表的行启用 `content-visibility: auto`
- **少写 DOM（仅安卓端）**：封面墙按预测量位置只更新视野内的卡片、数值变了才写样式；进度条按千分位百分比和取整秒数变化才写；歌词同步在 `requestAnimationFrame` 里限制到约 30fps
- **标签归并与曲目去重**：专辑名做归一化（统一引号、循环剥掉结尾的括号后缀），同一张专辑的不同写法合并成一组，组名取最短的原始标签；同名曲目若出现在另一个目录（迁移副本），只保留一条
- **版本说明**：APK 的壳（`classes.dex` 与 `AndroidManifest.xml`）和 1.1.1 一致，包内 versionName 仍是 1.1，这次只换了 `assets/`（页面 + 4 个字体文件）；用文件名 `AlbumWall-1.2.apk` 和 tag `v1.2` 区分，直接覆盖安装即可，若系统提示版本冲突则先卸载旧版

**2026-12-08 · 文档与线上版**

- 开启 GitHub Pages，`index.html` 直接在线可玩：<https://quu-hqy.github.io/album-wall/>
- README 顶部加了 10 秒演示动图；补了一份[英文说明](README.en.md)

**2026-12-08 · 安卓 v1.1.1（本地播放优化）**

壳没动，只换了包里的页面。针对后台播放和滑动卡顿做了这些：

- **绕开 Web Audio**：安卓下不再给 `<audio>` 套 `createMediaElementSource`，声音直接由媒体元素出，避免息屏/切后台时音频线程被节流
- **播放不再延迟 140 ms**：打开专辑时直接 `play()`，出错统一走一次 `playAudio()`
- **后台停动画**：`visibilitychange` 时取消 `requestAnimationFrame`，回到前台再恢复，并补一次进度与歌词
- **出错自愈**：`error` 事件里重载一次并跳回原进度；通知栏进度每 5 秒用 `timeupdate` 校正一次
- **列表虚拟化**：专辑列表和曲目列表加了 `content-visibility: auto`
- **封面墙省算力**：位置改成预测量（`offsetLeft` + `scrollLeft`），只更新视野附近的卡片，不再每帧对每张卡调 `getBoundingClientRect`
- **兜底**：时长预读加 4 秒超时，扫描本地音乐加 25 秒超时提示

**2026-12-08 · v1.1**：首个公开版本，Windows exe + 网页版 + 安卓 APK。

## 自己改

改 `index.html` 刷新就能看到效果，不需要装任何东西。想动安卓端，把 `android/assets/index.html` 和壳工程里的 `LocalMusic` 桥接对上即可：原生 → 页面用 `window.__playerCmd(c)`，支持 `play`、`pause`、`next`、`prev`、`seek:<毫秒>`，仓库版另有 `lyr`（开播放页并切歌词）和 `close`（收起播放页并暂停）；页面 → 原生是 `LocalMusic.scan()`、`openAllFiles()`、`colorOf()`、`state()` 和几个 `window.__*` 回调。

## License

MIT
