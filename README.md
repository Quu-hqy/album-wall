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
| Windows | 单文件 exe（约 35 KB），双击即用，页面释放到 `%LOCALAPPDATA%\AlbumWall\app` 后交给系统里的 Edge/Chrome 以独立配置目录打开 | [`windows/AlbumWall-1.7.1.exe`](windows/AlbumWall-1.7.1.exe) |
| 任意桌面系统 | 单文件网页版，用浏览器打开就是同一个界面；也可以直接看[线上版](https://quu-hqy.github.io/album-wall/) | [`index.html`](index.html) |
| Android | APK，WebView 壳 + 前台服务（包名 `com.album.wall`，原生 `MediaPlayer` 出声 + 音频焦点 + 唤醒锁，120Hz 渲染优化 + 通知栏五键：词 / 上一首 / 播放 / 下一首 / ✕，文件管理器里可直接「用专辑墙打开」音频） | [`android/AlbumWall-1.6.0.apk`](android/AlbumWall-1.6.0.apk) |

三者跑的是同一套界面逻辑。exe 里不含浏览器内核，页面是内嵌在程序里的，运行时释放出来交给系统浏览器，所以只有 100 KB。

exe 和 APK 都在 [Releases](https://github.com/Quu-hqy/album-wall/releases/latest) 里，点头像旁边的 `Download` 就能拿。

## 怎么用

1. **Windows**：下载 `AlbumWall-1.7.1.exe`，双击运行。
2. **网页版 / 其他系统**：下载 `index.html` 双击用浏览器打开，或者直接开[线上版](https://quu-hqy.github.io/album-wall/)。
3. **Android**：安装 APK → 「扫描本地音乐」读取系统媒体库；长按按钮可以用系统文件选择器指定文件夹。
4. **安卓上从文件管理器直接打开**：在任意文件管理器里点一个音频文件 →「打开方式」里会出现「我的专辑墙」，选中即播（单曲会作为一张临时专辑插到最前面）；系统分享面板里也能选它，效果一样。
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
| 全屏 / 退出全屏 | `F`（exe 双击启动本来就是全屏窗口） | 系统手势 |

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
- **安卓**：通过原生桥 `LocalMusic` 扫描系统媒体库、取封面主色，并把播放状态同步到通知栏与锁屏（副标题写成「艺人 - 专辑」，封面取当前专辑封面，加载失败会依次换同专辑其他封面再退回程序绘制）；通知栏展开有 5 颗按钮「词 / 上一首 / 播放·暂停 / 下一首 / ✕」，六枚图标是同一套自绘几何稿（24dp 画布、15dp 实体高度、2.3dp 统一线宽、圆角端点），折叠态显示中间三颗，按钮指令回落到页面执行

整个播放器是一个 HTML 文件：没有构建、没有依赖、没有框架。封面墙用 scroll-snap，打开动画用 Web Animations API，歌词同步在 `requestAnimationFrame` 里对 `currentTime` 做线性定位。

## 已知问题

- **v1.3.x 的签名和 v1.2.1 不一样**：v1.2.x 的壳是另一次构建签的（证书 `CN=AlbumWall`），v1.3.x 用回了本机原有的 `keystore.jks`（证书 `CN=Pomodoro Clock`）。手机上如果装着 v1.2.1，直接安装会被系统拒绝，先卸载旧版再装 v1.3.x 即可（本地音乐在系统媒体库里，不受影响）；从 v1.3.0 往后（包括 v1.3.1）都用同一把密钥，可以直接覆盖升级。
- **安卓的播放已经搬到原生层（v1.5.0）**：v1.4.0 只改了预加载和本地服务，实测播放时钟几乎不漂，但听感上仍有细碎断音——说明卡的不是媒体时钟，而是音频输出这一层。v1.5.0 按系统音乐、QQ 音乐的做法重做：解码和出声都交给应用进程里的 `MediaPlayer`，前台服务 + 音频焦点 + `setWakeMode(PARTIAL_WAKE_LOCK)`，WebView 只当界面（页面用一个同接口的 shim 替掉 `<audio>`，队列、歌词、通知逻辑一行没动）。原生解不了的格式会当场退回 `<audio>`，示例专辑那几首页面合成的曲子也仍然走 `<audio>`。
- **exe 把内置页面释放到固定目录**：`%LOCALAPPDATA%\AlbumWall\app\index.html`，然后用 Edge/Chrome 以独立配置目录（`%LOCALAPPDATA%\AlbumWall\browser`）打开，所以曲目缓存不会和你日常浏览器的数据混在一起。想改界面就重新跑 `windows/build_exe.ps1`；安卓端特有的 120Hz 渲染优化（交替光晕、高刷降频写入 DOM 等）只在 `android/assets/index.html` 里。
- **扫描 / 导入的结果会留在本地**：安卓扫完把曲目表写进应用私有目录 `library.json`（含每首歌的绝对路径），下次开 App 直接按路径把 token 注册回来，页面立刻画出上次的专辑墙，不再扫一遍 MediaStore；删掉的歌下次启动会被自动剔掉。网页版和 exe 把曲目表和封面缩图（320 px JPEG）写进 localStorage，重开直接恢复界面。区别是浏览器拿不到文件句柄，所以恢复出来的曲目要先「导入文件夹」重新连一次才能播——重新连的时候标签直接从缓存取，不再解析一遍。
- **网页版的解码能力取决于浏览器**。mp3 / m4a / flac / wav 一般没问题，其他格式能不能放，看浏览器给不给面子。

## 目录

```
windows/AlbumWall-1.7.1.exe     Windows 可执行版（约 35 KB，内置当前 index.html）
windows/AlbumWall.cs          exe 的启动器源码（释放页面 + 找 Edge/Chrome 以独立配置打开）
windows/build_exe.ps1         本机打包脚本（gzip 页面 → csc 编 winexe → 自动校验释放结果）
windows/app.ico               exe 图标
index.html                    同一套界面的源码，也是网页版
android/AlbumWall-1.6.0.apk   安卓安装包（原生 MediaPlayer 播放 + 通知栏五键 + 扫描缓存 + 文件管理器打开方式）
android/assets/index.html     安卓端页面源文件（与 APK 内页面一致，含 lyr / close 指令与外部打开入口）
android/build_apk.ps1         本机打包脚本（aapt2 → javac → d8 → zipalign → apksigner）
docs/demo.gif                 顶部那段 10 秒演示动图
docs/                         截图
```

## 更新记录

**2026-12-28 · v1.7.1（拿真机当普通用户跑了三遍，修掉 8 处小毛病）**

Windows `AlbumWall-1.7.1.exe`（35,328 字节）与网页版 `index.html` 一起更新；安卓端页面这次没动，APK 仍是 1.6.0。

**界面上的硬伤**

- **导入之后会落到另一张专辑上**：界面状态以前只记序号（`ai`），重新选文件夹后专辑数、排序稍有变化（例如 54 → 53 张），序号就指向了别的专辑。现在 `aw_ui_v1` 多记一个「标题 + 艺人」的专辑身份 `ak`，恢复时先按身份找，找不到才退回序号；
- **进度条右侧一直是 `-0:00`**：曲目时长要播放或读元数据时才拿到，以前拿到就只放在内存里，重启就丢。现在单独存一张 `aw_dur_v1` 小表（「专辑|曲目 → 秒」，约 10 KB，不重写几 MB 的封面缓存），下次打开总时长直接就在；真拿不到时长就显示 `--:--`，不再显示 `-0:00`；
- **提示条压住播放键和时长**：提示条原来在底部居中，播放页底下正好是进度条 + 上一首/播放/下一首，长文案会盖住控件，封面墙底部也会盖住 `48 / 53 张专辑`。现在提示条固定在顶部居中，两边只留角标按钮，怎么都不会挡；
- **专辑列表第一行被切掉一半**：列表会滚动到当前专辑居中，顶上那一行只剩半个封面，看着像渲染坏了。现在滚动容器带渐变遮罩，只在真的滚动到中间时才从顶部淡出，第一行贴在最上面时是完整的；
- **列表淡入太慢**：面板入场 0.5s → 0.32s，行级联 35ms → 18ms，打开不再先黑一屏；
- **窗口窄的时候底栏被顶出屏幕**：标题折成三行会把播放键挤出去（网页版小窗口、竖屏都遇到过）。现在标题按「底栏是否出界」再收字号，最多连收 20 档；
- **Edge 的「翻译此页面？」气泡**：启动器补了 `--disable-features=Translate,TranslateUI --lang=zh-CN`，页面也带上 `lang="zh-CN" translate="no"`，英文歌名不会再触发翻译提示。

**验证**（都在本机真实 53 张专辑、476 个文件上跑）

- 冷启动：全屏窗口 1707×1067、恢复到上次那张专辑和那首歌、进度条显示真实总时长 `-1:11`（旧版这里是 `-0:00`）；
- 重选文件夹：476 个文件约 4 秒读完（标签全部命中缓存），导入后停在同一张专辑，不再跳到隔壁；
- 列表：滚动到当前专辑时首行是渐隐的，不再是被裁一半的封面；搜索 `crimson` 能筛出 3 张；
- 提示条：播放页里改到顶部，底部三个按键和 `0:04 / -1:06` 都不再被遮。

**2026-12-28 · v1.7.0（全屏启动回来了 + 导入之后仍停在上次那个界面）**

Windows `AlbumWall-1.7.0.exe`（34,304 字节）与网页版 `index.html` 一起更新；安卓端不受影响，APK 仍是 1.6.0。

**全屏没了**：v1.6.0 重写启动器时漏掉了 `--start-fullscreen`，所以双击 exe 只会开一个普通大小的窗口。这一版把它加回去，冷启动就是全屏；页面里另外加了 `F` 键切换全屏（`Esc` 退出），浏览器里打开 `index.html` 也能全屏了。

顺带修了两个会让「新装的 exe 好像没生效」的坑：

- 启动器之前没写程序集版本，`AssemblyVersion` 一直是 `0.0.0.0`，而它用这个版本号当「页面解压戳」——版本号不变就不会替换 `%LOCALAPPDATA%\AlbumWall\app\index.html`，升级后可能继续跑上一版的页面。现在打包脚本按版本号写入 `AssemblyVersion`（1.7.0.0），换版本必定重新解压；
- 如果旧的专辑墙窗口还开着，再双击 exe 只会把 URL 交给已经存在的浏览器进程，`--start-fullscreen` 不生效。先关掉旧窗口再启动，全屏才会生效。

**导入之后不是上次的播放界面**：`importEntries()` 结尾只做了 `build()`，没有恢复上次的界面状态，所以一导入就被丢回封面墙。现在导入结束后会调用 `applyUI(readUI())`，回到上次离开的位置：同一张专辑、同一首、播放页开着就还开着，`词` / `曲目` 视图也照旧（仍为暂停状态，不会自己响）。

**验证**：本地静态服务注入一份 3 张专辑的 `aw_lib_v1` + `aw_ui_v1`（第 2 张、第 2 首、歌词视图、播放页打开），重开确认恢复正确；再模拟导入 1 个文件，导入后播放页仍然开着、视图仍是歌词；新 exe 编完自动比对释放页面 md5 与仓库 `index.html` 一致（`180FA501…`），并实测冷启动窗口尺寸 1707×1066 与屏幕 1707×1067 一致，即真全屏。

**2026-12-27 · v1.6.1（修桌面端封面全部变成代码画的占位图）**

Windows `AlbumWall-1.6.1.exe`（33,792 字节）与网页版 `index.html` 一起更新；安卓端页面与功能没有变化，APK 仍是 1.6.0。

**现象**：1.6.0 装好、正常用了一次之后，重开再「导入文件夹」连同一个文件夹，专辑墙上所有封面都变成渐变加标题文字的占位图，一首歌的真封面都读不出来。

**根因**：v1.6.0 加的「曲目表缓存」只存了文本字段（歌名、艺人、专辑、时长、歌词），**封面没有进缓存**——`metaFromCache()` 返回的 `cover` 是 `null`。而导入时只要缓存命中就直接跳过了文件解析，于是「每首歌的封面图」全是空的，专辑分组里一张内嵌封面都收不到，只能落到 `drawCover()` 生成的占位图；更糟的是 `saveLib()` 又把这张占位图当成专辑封面存回 `localStorage`，越用越固化。也就是说：**第一次导入是好的，从此以后每次导入都没有封面**。

**修法（只补封面这一条链路，其它逻辑不动）**：

- 缓存里多留两样东西：每个专辑分组记住自己的第一个文件（`firstFile`），以及上次存下来的、以 `data:` 开头的专辑缩图（`blob:` 地址重开就失效，一律不认；上一版写进去的现画占位图也带标记，不再当真封面用）；
- 专辑封面改成四级兜底：文件夹里的封面图 → 命中解析时的内嵌封面 → **单独把这张专辑的第一首读一次封图** → 上次存的专辑缩图 → 最后才 `drawCover()`。真封面永远优先于缓存缩图，所以上一版把占位图存进缓存也不会盖住真封面；封面是按专辑来的，一次导入最多多读「专辑数」个文件，不会退回整库重解析，缓存省时间的意义还在；
- 启动恢复时如果缓存里的封面不是 `data:`（早期版本遗留的失效地址），提示「其中 N 张的封面要重新导入一次才会显示」，不再让人以为封面本来就该是占位图。

**离线验证**：`node --check` 通过；内置浏览器注入一份带真实 `data:` 封面的 `aw_lib_v1`，再模拟导入同名文件，确认命中缓存后专辑封面就是缓存里那张原图（`img.src` 与缓存封面逐字节相同），并且回写缓存里存的仍是这张真封面。

**2026-12-26 · v1.6.0（通知栏跟播放真正同源 + 曲目表落地，三端都不再重复扫）**

安卓 APK（versionCode 7 / versionName 1.6.0，323,878 字节）、网页版 `index.html`、Windows `AlbumWall-1.6.exe` 三份一起更新。

**通知栏为什么还是不同步**：v1.5.0 把出声搬到原生之后，WebView 里就不再有正在播放的媒体了——息屏后这个页面会被 Chromium 当成后台静默页降频，`setInterval` 里的位置采样和「每 5 秒推一次状态」的心跳跟着停，通知栏 / 锁屏拿到的还是几秒前的位置，切歌时甚至会停在上一次的状态。系统音乐、QQ 音乐这类播放器不是这么做的：**前台服务自己持有 PlaybackState，由播放器喂位置**，界面进程卡不卡都不影响。v1.6.0 照这个改：

- `NativePlayer` 的 250 ms 位置 ticker 每 4 拍（1 秒）把真实位置和 `isPlaying()` 通过新加的 `Clock` 回调交给 `MainActivity`，再进 `PlaybackService.syncPos()`；
- `PlaybackService` 新增 `applyState()`：只 `setPlaybackState()`（播放中带速度 1.0，由系统自己推算进度），**不重建通知**，所以通知栏不会每秒闪一下；只有播放/暂停翻转或元数据变化才走 `render()` 重建通知；
- 播放、暂停、播完、拖动这几个瞬间由 `nativeEvent()` 立即同步，不再等页面心跳；
- 页面侧保留原来的推送通道，但 `update()` 现在会比对标题/艺人/专辑/封面 token/播放状态，只有真变化才重建通知，纯位置变化只更新 state。

**扫描结果持久化（三端）**：

- 安卓：扫完把曲目表（含每首的绝对路径、时长、歌名、艺人、专辑、内嵌歌词）写到应用私有目录 `library.json`，`onPageFinished` 时先读缓存 → 按路径把 token 重新注册进 `LocalServer` → 调 `window.__restoreLib()` 让页面直接画墙。文件被删掉或改名会在这一步自动剔除并回写缓存，一首都不剩才退回全量扫描。首次安装后扫一次，之后每次打开都是秒进。
- 网页版 / exe：曲目表 + 每张专辑 320 px 的封面缩图写进 `localStorage`（`aw_lib_v1`）；重开直接恢复专辑墙，点播放会提示先「导入文件夹」重新连一次文件——重新连的时候用文件名做键命中缓存，跳过 ID3/MP4/FLAC 的标签解析。
- 三端都记「上次的界面」：当前第几张专辑、第几首、播放页开着没有、歌词还是曲目视图（`aw_ui_v1`），重开回到同一个位置；恢复出来的播放页是暂停状态，不会自己响。

**Windows 启动器重写**：页面不再释放到 `%TEMP%`，改成 `%LOCALAPPDATA%\AlbumWall\app\index.html` 并交给 Edge/Chrome 用独立配置目录打开——file:// 的 localStorage 是按路径隔离的，路径固定下来缓存才留得住。打包脚本 `windows/build_exe.ps1` 会在编完之后自己跑一次 `/x` 释放并比对 md5，不一致就报错。

**离线验证**：`node --check` 过页面脚本；用本地静态服务在内置浏览器里注入 `__restoreLib()`，核对恢复后的专辑数、标题、播放页与歌词视图、`aw_ui_v1` 回写；模拟导入两个文件，确认命中缓存标签（`缓存专辑`）的一首直接复用、没缓存的走解析；exe 编完自动比对释放出的页面 md5 与仓库 `index.html` 一致。

**2026-12-26 · 安卓 v1.5.0（播放搬到原生层：MediaPlayer + 音频焦点 + 唤醒锁）**

重编安卓壳并打包（APK 319,782 字节；versionCode 6 / versionName 1.5.0），页面 `android/assets/index.html` 95,747 字节；与 v1.4.0 同一把 `keystore.jks` 签名，可直接覆盖安装。

**为什么 v1.4.0 还不够**：v1.4.0 修的是「息屏约 2 分钟后整首停掉」，那之后页面的时钟探针显示偏差稳定在 0.2–0.3 秒、没有 `pause` / `error`——但听感上仍有一下一下的细小断续。这说明媒体时钟没停，卡的是**音频输出这一层**：Chromium 的媒体管线跑在 WebView 渲染进程里，息屏后该进程被系统降级，44.1 kHz 送进 48 kHz FastMixer 的缓冲偶尔接不上。

**其他播放器是怎么做的**：系统音乐、QQ 音乐这类播放器都不在渲染进程里出声——解码和输出放在应用进程，配前台服务（`mediaPlayback` 类型）+ `AudioManager` 音频焦点 + `PARTIAL_WAKE_LOCK`，界面进程卡不卡都不影响出声。

v1.5.0 照这个做：

- 新增 `NativePlayer.java`：`MediaPlayer` + `AudioAttributes(USAGE_MEDIA / CONTENT_TYPE_MUSIC)` + `AudioFocusRequest` + `setWakeMode(PARTIAL_WAKE_LOCK)`；来电话或别的 App 抢焦点自动暂停，焦点回来再续播；播完/跳转/出错都会回传事件。
- 页面不改队列逻辑：`<audio>` 被换成一个同接口的 shim（`paused` / `currentTime` / `duration` / `volume` / `play` / `pause` / `load` / `addEventListener`），`currentTime` 用「原生位置 + 单调时钟外推」算，进度条和歌词照样跟手；原生播放器的事件再以同名事件回灌，`ended → 下一首`、通知栏五键、锁屏进度全部复用原来的代码。
- 兜底：示例专辑那几首是页面现算的 WAV（`blob:`），MediaPlayer 放不了，这类源仍然走 `<audio>`；某一首原生解不了就当场退回 `<audio>` 播这首，不影响其他歌。
- 顺带把「文件管理器打开方式」也接到同一条链路上：外部文件登记进本地服务后，直接交给 `MediaPlayer` 解码。

离线验过的部分：`javac` + `d8` 全量重编通过；页面脚本 `node --check` 通过；把 shim 单独抽出来用假的 `LocalMusic` 跑了 15 条用例（起播传参、位置外推、拖动 seek、暂停、播完、切歌、`blob:` 退回、原生报错退回、音量）全部通过。

**2026-12-26 · 安卓 v1.4.0（后台播放断停修复 + 文件管理器「打开方式」）**

重编安卓壳并打包（APK 311,590 字节；versionCode 5 / versionName 1.4.0），页面 `android/assets/index.html` 90,446 字节；与 v1.3.x 同一把 `keystore.jks` 签名，可直接覆盖安装。

**后台「卡顿」的实测结论**（Android 16 / vivo V2445EA，全程用 adb 抓证）：

- 息屏后第 2 分 03 秒——正好是 2:03 那首放完的时刻——`dumpsys media_session` 从 `PLAYING` 掉到 `PAUSED`，`logcat` 里 `AudioTrack` 走了一遍 `stop → start → stop`，位置落到下一首的 17 秒。也就是说不是拖慢，是**切歌瞬间播放被停掉**。
- `dumpsys media.audio_flinger` 显示我们的轨是 Fast track（44100 Hz，写入 48000 Hz FastMixer，mixPeriod 5.33 ms），欠载计数 9 次，但后台 60 秒内没有增长——所以后台期间并没有持续欠载，问题集中在切歌那一下。
- 根因：页面 `audio.preload = 'metadata'`，只在切歌时才去 `127.0.0.1` 的本地 HTTP 服务取音频；此时 WebView 渲染进程已被系统降到后台优先级，请求来不及供上，Chromium 直接把 AudioTrack 停掉。

修法：安卓端 `audio.preload = 'auto'`（切歌前整首已缓冲），本地服务加 `setTcpNoDelay(true)`、`setSoTimeout(20s)`、输出缓冲 64 KB、线程池 4 → 6。

验证：同一台机器息屏连播 6 分 33 秒、自动跨 4 首，页面每 15 秒采集一次的「时钟偏差」稳定在 0.2–0.5 秒，全程无 `pause` / `error`。

**文件管理器「打开方式」**：

- `AndroidManifest.xml` 给 `MainActivity` 加了 `VIEW`（`content` / `file` + `audio/*`，含 `OPENABLE`）和 `SEND`（`audio/*`）两个 intent-filter，文件管理器的「打开方式」和系统分享里都会出现「我的专辑墙」。
- 收到文件后 `MainActivity` 把它登记进本地服务（`content://` 先查 MediaStore 真实路径，查不到就复制到应用缓存），页面把它作为一张临时专辑插到最前面并直接播放；`EXTRA_STREAM` 同时兼容 Uri 和字符串两种传法。
- 实测：`file://` 与 `content://media/...` 的 `VIEW`、以及 `SEND` + 字符串 `EXTRA_STREAM`，冷启动（进程被杀）与热启动（`onNewIntent`）四条路径都能直接开播。

另外开了 `WebView.setWebContentsDebuggingEnabled(true)`，页面把播放事件（`play` / `waiting` / `stalled` / `error` / `ended` 和每 15 秒一次的时钟偏差）写到 logcat 的 `AWPLAY`，以后手机上有异常，`adb logcat -s AWPLAY` 就能拉出完整时间线。

**2026-12-22 · 安卓 v1.3.1（通知栏按键精修：六枚同风格自绘图标）**

重编安卓壳并打包（`classes.dex` 45,084 字节，APK 307,494 字节；versionCode 4 / versionName 1.3.1），页面仍用 `android/assets/index.html`（87,755 字节）；与 v1.3.0 同一把 `keystore.jks` 签名，可直接覆盖安装：

- **六枚按钮图标统一重画**：`ic_action_lyrics`（词）、`ic_action_prev`（上一首）、`ic_action_play`（播放）、`ic_action_pause`（暂停）、`ic_action_next`（下一首）、`ic_action_close`（✕），全部按同一套几何规范绘制——24dp 画布、15dp 实体高度、2.3dp 统一线宽、圆角 / 圆头端点，五个屏幕密度各一份，共 30 张 PNG。
- **替换系统旧位图**：上一版「上一首 / 播放·暂停 / 下一首」用的是 `android.R.drawable.ic_media_*` 老式位图，边缘发毛、粗细也不一致；这一版全部换成自绘图标，五颗按钮在通知栏里对齐、粗细和圆角终于统一。
- **「词」字换字重**：不再用微软雅黑粗体，改用 Noto Sans SC 430 字重（常规偏细一点），和两侧图标的笔画轻重协调。
- **通知文案收成两行**：去掉 `setSubText(album)`，副标题直接用页面传来的「艺人 - 专辑」，避免部分系统多出一行专辑名；标题与副标题各占一行，和参考样式一致。
- **行为不变**：五键顺序、折叠态显示中间三颗、`lyr` / `close` 指令、Android 13+ 自定义 Action 都与 v1.3.0 一致。

**2026-12-22 · 安卓 v1.3.0（通知栏五键：词 / 上一首 / 播放 / 下一首 / ✕）**

重编安卓壳并打包（`classes.dex` 44,832 字节，APK 293,477 字节；versionCode 3 / versionName 1.3.0），页面用 `android/assets/index.html`（87,755 字节）：

- **通知栏五键**：`PlaybackService.buildNotification()` 按顺序放「词 / 上一首 / 播放·暂停 / 下一首 / ✕」五颗按钮，`MediaStyle.setShowActionsInCompactView(1, 2, 3)` 让折叠态仍只露出中间三颗（上一首 / 播放 / 下一首）；新增两枚白色图标资源 `ic_action_lyrics`（自绘「词」字）与 `ic_action_close`（✕），五档屏幕密度各一份
- **「词」按钮**：PendingIntent 带 `cmd=lyr` 拉起 `MainActivity`，`onNewIntent` 把指令交给页面；页面 `__playerCmd('lyr')` 打开播放页并切到歌词视图，不打断正在进行的播放。若页面还没加载完（冷启动场景），指令先存进 `pendingCmd`，等 `onPageFinished` 后再补发
- **「✕」按钮**：`PlaybackService` 收到 `cmd:close`（或 Android 13+ 系统媒体控件通过 `MediaSession.Callback.onCustomAction` 发来的 `close`）后，给页面发 `close` 收起播放页并暂停、释放 WakeLock、`stopForeground(true); stopSelf()` 撤掉通知并结束后台服务；新增 `stopped` 标记，避免页面随后的暂停状态把通知又刷出来
- **顺手修好中间的播放 / 暂停键**：之前这颗发的是页面不认识的 `toggle` 指令，现在按当前状态直接发 `play` 或 `pause`
- **Android 13+ 系统媒体控件**：`PlaybackState` 里同样登记 `lyr` / `close` 两个自定义 Action，控制中心 / 锁屏也能看到并使用这两颗按钮
- **签名说明**：这一版用本机 `keystore.jks`（证书 `CN=Pomodoro Clock`）签名，与 v1.2.1（证书 `CN=AlbumWall`）不同；手机上装过 v1.2.1 的先卸载旧版再安装，详见「已知问题」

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

改 `index.html` 刷新就能看到效果，不需要装任何东西。想动安卓端，把 `android/assets/index.html` 和壳工程里的 `LocalMusic` 桥接对上即可：原生 → 页面用 `window.__playerCmd(c)`，支持 `play`、`pause`、`next`、`prev`、`seek:<毫秒>`、`lyr`（开播放页并切歌词）和 `close`（收起播放页并暂停）；页面 → 原生是 `LocalMusic.scan()`、`openAllFiles()`、`colorOf()`、`state()` 和几个 `window.__*` 回调。

## License

MIT
