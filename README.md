<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png" alt="PiliPlus logo">
    <h1>PiliPlus · Liquid Glass</h1>
</div>

<div align="center">

中文 | [English](README.en.md)

![GitHub repo size](https://img.shields.io/github/repo-size/chiyansama/Piliplus-Liquid-Glass)
![GitHub Repo stars](https://img.shields.io/github/stars/chiyansama/Piliplus-Liquid-Glass)
![GitHub all releases](https://img.shields.io/github/downloads/chiyansama/Piliplus-Liquid-Glass/total)
![License](https://img.shields.io/badge/license-GPL--3.0-blue)

</div>

> [!IMPORTANT]
> **非官方分支声明**
> 本仓库是 [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) 的**个人非官方分支（fork）**，仅用于个人学习、自用与代码备份。
> 本分支与上游作者、哔哩哔哩（bilibili）官方均无任何关联，未获其认可、授权或背书，也不是上游发布的正式版本。
> 本分支在原项目基础上做了面向 iOS「液态玻璃（Liquid Glass）」外观与 Apple 风格界面的修改，逐项列于[本分支的改动](#本分支的改动)。

## 项目简介

PiliPlus 是一个使用 Flutter 开发的第三方哔哩哔哩客户端，支持 Android、iOS、Pad、Windows 与 Linux。

本分支基于上游提交 [`c29576f`](https://github.com/bggRGjQaUbCoE/PiliPlus/commit/c29576f97)（2026-12-27），在其之上完成以 iOS「液态玻璃（Liquid Glass）」与 Apple 风格界面为主的改动，并在 iOS 27.0.1 真机与 iOS 27.3 模拟器上验证。改动集中在界面外观、登录交互、iOS 构建/同步流程与一处依赖稳定性修复；其余功能与上游保持一致。完整提交与差异见 `git log --oneline c29576f..main` 与 `git diff c29576f..main`。

## 实机截图

<p align="center">
  <img src="assets/screenshots/ios_glass_overview.jpg" width="100%" alt="液态玻璃界面总览">
</p>

<p align="center">总览：iPhone 13 Pro Max（iOS 27.0.1）实机截图，按从左到右、从上到下依次对应下方 6 张单图。</p>

| 实机截图 | 对应界面与玻璃特性 |
| --- | --- |
| <img src="assets/screenshots/ios_login_glass_window.jpg" width="180" alt="登录玻璃浮窗"> | **登录浮窗**：短信验证码登录以居中玻璃浮窗呈现，顶部登录方式切换为液态玻璃滑轨滑块，底部为悬浮玻璃底栏 |
| <img src="assets/screenshots/ios_settings_capsule_search.jpg" width="180" alt="设置页胶囊搜索框"> | **设置页**：顶部胶囊搜索框采用玻璃胶囊样式 |
| <img src="assets/screenshots/ios_search_capsule_search.jpg" width="180" alt="搜索页胶囊搜索框"> | **搜索页**：玻璃胶囊搜索框，搭配热搜、搜索历史与搜索发现 |
| <img src="assets/screenshots/ios_comment_glass_menu.jpg" width="180" alt="评论长按玻璃菜单"> | **评论长按菜单**：举报、复制全部、自由复制、保存评论，居中玻璃悬浮菜单 |
| <img src="assets/screenshots/ios_video_glass_actions.jpg" width="180" alt="视频更多操作玻璃面板"> | **视频更多操作**：添加至稍后再看、查看笔记、离线缓存、保存封面、定时关闭、播放地址、重载视频、超分辨率、播放器音量、CDN 设置，浮动玻璃面板 |
| <img src="assets/screenshots/ios_profile_glass_menu.jpg" width="180" alt="个人主页玻璃菜单"> | **个人主页菜单**：分享主页、添加至桌面、大会员经验、登录设备/记录、硬币/经验记录、粉丝勋章、空间设置，玻璃下拉菜单 |

## 本分支的改动

<!-- fork-release-notes:start -->
### 2.2.2-pre3-L3.0 更新

- **iOS 界面细节（L2.4–L2.9）**：对话框材质化与按压反馈，支持系统「增强对比度」（L2.4）；设置页改为 iOS 分组样式，隐藏被系统覆盖的设置项，选择弹窗改为打勾样式，关于页分组展示（L2.6、L2.7）；活动指示器、字距归零、17pt 半粗标题、发丝线分隔与连续圆角卡片（L2.8）；大标题与 Cupertino 图标构建时生成（L2.9）
- **番剧地区限制解锁**：内嵌 mihomo 出站代理（`third_party/pili_clash`），导入 Clash 订阅后，遇到地区限制自动测试香港/台湾/澳门节点并用首个可用节点重试番剧与播放地址请求，视频流保持直连（L2.5）
- **搜索**：香港/台湾结果合并进番剧搜索（L2.6）
- **布局**：动态与评论布局支持拖拽调整大小（`4c1b865`）
- **上游同步**：下载面板新增默认下载画质/音质设置；播放器新增「仅连播当前视频分 P」的连播模式；修复 iOS 短信验证码自动填充重复；另有播放、下载、动态与登录等多项修复
- **依赖升级**：同步上游最新依赖版本
<!-- fork-release-notes:end -->


依据 GPLv3，修改内容逐项说明如下（完整差异见 `git log --oneline c29576f..main` 与 `git diff c29576f..main`）：

### 液态玻璃（Liquid Glass）界面

- **悬浮底栏玻璃化**：`lib/common/widgets/floating_navigation_bar.dart` 改为磨砂玻璃质感（背景模糊 + 描边/阴影），并**默认开启**（上游默认关闭）。可在「设置 → 样式 → 悬浮底栏（液态玻璃）」中关闭。各平台通用。
- **iOS 26+ 原生底栏**：新增 `lib/common/widgets/native_glass_tab_bar.dart`，并在 `ios/Runner/AppDelegate.swift` 中以 PlatformView 承载系统 `UITabBar`，在 iOS 26 及以上获得系统原生的液态玻璃外观（含选中态与角标）；iOS 26 以下自动回退为 Flutter 绘制的玻璃底栏。需要在 Xcode 26 及以上版本编译。
- **玻璃弹窗 / 底部面板 / FAB / SnackBar**：新增 `lib/scripts/material/liquid_glass.patch`，为 `material_ui` 的 `BottomSheet`、`Dialog`、`FloatingActionButton` 与浮动 `SnackBar` 增加玻璃表面（`lib/src/glass_surface.dart`）：18px 背景模糊叠加饱和度提升（接近系统底栏）、42% 底色透明度、1px 白色描边。仅 iOS 且底色不透明时生效，由 `lib/scripts/patch.ps1 iOS` 在构建时应用到 Pub 依赖。**必须经构建脚本打补丁后才能看到该效果**，直接 `flutter run` 不会包含该补丁。
- **折射玻璃着色器**：新增 `shaders/liquid_glass.frag` 与 `lib/scripts/material/liquid_glass_widget.patch`，在 `material_ui` 中提供 `LiquidGlassWidget`：对玻璃区域背后的画面做边缘折射采样，并根据背景亮度自适应玻璃明暗，而不是叠加厚重着色；同时修复弹出时的黑屏闪烁、边缘高光断裂与玻璃上文字发灰的问题。用于在 iOS 26 以下或无法使用系统原生玻璃时保持接近液态玻璃的观感，由 `lib/scripts/patch.ps1 iOS` 在构建时应用。
- **通用玻璃面板与胶囊搜索框**：新增 `lib/common/widgets/glass_panel.dart`，统一提供玻璃悬浮面板与胶囊样式，覆盖 Toast、加载指示、浮动操作菜单、视频控制/弹幕面板、文本输入面板、各搜索页的胶囊搜索框，以及头像背后的圆形玻璃底板；iOS 上登录弹窗同时修正了键盘弹出时的位置。
- **登录浮窗与滑轨滑块**：登录页改为居中的悬浮玻璃窗（`LoginPageController.showLogin` 使用 `showDialog` + 玻璃 `Dialog`），不再跳转到独立页面；顶部登录方式切换改为 `CupertinoSlidingSegmentedControl` 滑轨滑块（无图标），支持点击与左右滑动切换。登录成功后，新账号会自动用于全部账号用途。
- **评论长按玻璃菜单**：`lib/pages/video/reply/widgets/reply_item_grpc.dart` 中，iOS 上的评论“更多”菜单改为浮动的玻璃操作菜单，不再从底部弹出；其他平台保持底部弹窗。
- **图片长按卡片**：`lib/common/widgets/image/image_save.dart` 中，iOS 保存图片卡片使用半透明圆角卡片，弹出时背景逐渐模糊（18px）并伴随轻微缩放，接近系统长按菜单观感。
- **连续圆角与去水波纹**：iOS 上对话框、底部面板、弹出菜单使用 `RoundedSuperellipseBorder` 连续圆角（对话框 30、底部面板顶部 30、弹出菜单 18）；关闭 Material 水波纹；勾选框改为圆形。

### Apple 风格配色与控件

- 新增「苹果原生配色」开关（「设置 → 样式 → 苹果原生配色」，仅 iOS 生效，默认开启）：使用 iOS 系统蓝/红/绿、分组灰与深浅表面色；开启时导航栏标题居中，深色模式下浮层使用比背景亮一级的灰色。关闭后回退到「应用主题」中的原有配色。
- iOS 上的开关采用系统风格主题（开启为绿色轨道 + 白色圆钮，关闭为浅灰轨道）。
- **胶囊 Tab 指示器、iOS 风格滑块与胶囊搜索标签**：新增 `lib/common/widgets/capsule_tab_indicator.dart`，iOS 上 Tab 选中态使用半透明胶囊背景替代下划线；`lib/utils/theme_utils.dart` 为 iOS 配置细轨道、带阴影白色圆钮的滑块主题；`lib/pages/search/widgets/search_text.dart` 中 iOS 默认采用胶囊圆角搜索标签（调用方显式指定圆角时保持原样）。

### 默认值调整（均可于设置中修改）

| 项目 | 上游默认 | 本分支默认 |
| --- | --- | --- |
| 悬浮底栏 | 关闭 | 开启 |
| 首页底栏收起 | 移动端开启（滚动时收起底栏） | 关闭（底栏常驻，仍可手动开启） |
| 播放缓冲大小 `bufferSize` | 4 MB | 32 MB |
| 播放缓冲时长 `bufferSec` | 16 s | 60 s |

### 稳定性修复

- **语义断言 / 卡顿**：上游依赖 `piliplus_share` 的 `RenderFadeImageLayout.visitChildren` 会按淡入 alpha 动态增减语义子节点，在语义树启用时触发每帧 `!semantics.parentDataDirty` 断言并反复写日志，造成明显卡顿。本分支将该依赖复制到 `third_party/piliplus_share`，并在 `pubspec.yaml` 的 `dependency_overrides` 中以本地路径覆盖，改为始终访问所有已挂载子节点。
- **Xcode 运行配置**：`Runner` scheme 的 Run 配置保持为 Debug（Flutter 不支持 Release 模式运行模拟器）；`Product → Archive` 仍使用 Release。

### iOS 构建

- 最低系统版本由 iOS 14.0 提升至 **iOS 15.0**（`ios/Podfile` 与 `project.pbxproj`）。
- 新增三个脚本（详见[构建（iOS）](#构建ios)与[同步上游](#同步上游)）：
  - `build_ios.sh`：准备专用的 Flutter 3.50.4 SDK、打补丁、编译未签名 Release 包并打开 Xcode；
  - `restore_build.sh`：还原构建过程中被临时改动的已跟踪文件（不会动你在 Xcode 里填写的 Team 与 Bundle ID）；
  - `sync_upstream.sh`：以 rebase 方式同步上游 `main`，保留本地改动。

> **验证范围**：以上改动仅在 iOS 上完成编译与真机 / 模拟器测试；Android、Windows、Linux、macOS 未做验证，行为可能与上游不同。

## 功能特性（来自上游）

以下功能全部来自上游项目，本分支未新增其他功能；完整清单、截图与说明请以上游 [README](https://github.com/bggRGjQaUbCoE/PiliPlus/blob/main/README.md) 为准。

- 推荐视频、最热、热门直播、番剧列表；搜索（热搜、历史、默认搜索词、时长筛选）、动态、直播分区、互动视频、专栏
- 视频播放：手势操作（双击快进/暂停、滑动调亮度音量、长按倍速等）、画质/音质/解码选择、弹幕与字幕、高能进度条、超分辨率、Live Photo、记忆播放、画中画
- 社区与账号：评论楼中楼、点踩、笔记、表情与富文本、私信、多账号与账号用途切换、动态/评论/视频举报、三连与投币动画
- 收藏夹与稍后再看管理、离线缓存、观看记录、WebDAV 备份与恢复、SponsorBlock、AI 原声翻译、SuperChat
- 桌面端附加能力：DLNA 投屏、极验/短信登录、视频截取动图等

## 下载

本仓库的 [Releases](https://github.com/chiyansama/Piliplus-Liquid-Glass/releases) 提供由本分支源码编译的 **iOS 未签名 IPA**（如 `PiliPlus_ios_2.2.2-pre3-L3.0.ipa`），可用于 SideStore 等工具侧载；IPA 与对应源码提交一同发布，遵循 GPLv3（见[许可协议与合规](#许可协议与合规)）。

发布版本号格式为 `<上游官方版本号>-L<主版本>.<小版本>`，其中 `L` 代表 Liquid Glass（液态玻璃）；常规小更新只递增小版本（如 `L1.2` → `L1.3`），改动较多的大版本更新才递增主版本（如 `L1.3` → `L2.0`）。例如 `2.2.2-pre3-L3.0` 表示基于上游 `2.2.2-pre3` 的本分支液态玻璃发布，IPA 文件名为 `PiliPlus_ios_<版本号>.ipa`。由于 iOS 仅接受纯数字点分的版本号，App 内部版本号（`CFBundleShortVersionString` 与 `CFBundleVersion`）按对应数字格式写入，如 `2.2.2-pre3-L3.0` 对应 `2.2.2.3.0`。

Releases 页面同时保留**当前版本与上一版本**两个 IPA（每次发布新版本时移除更早的那个），方便回退；更早的版本由上游 Releases 或自行编译获得。

如需自行编译或交由 App Store 签名分发，请按下方说明构建。如需上游官方发布的安装包，请前往 [上游 Releases](https://github.com/bggRGjQaUbCoE/PiliPlus/releases)。

## 构建（iOS）

### 环境要求

- macOS 与 Xcode 26 或更高版本（iOS 26 原生液态玻璃依赖新版 SDK；旧版 Xcode 仍可编译，但 iOS 26 上拿不到系统原生底栏）
- CocoaPods、PowerShell（`pwsh`）、Git，以及可用的网络
- Flutter **不需要**预先安装：脚本会按 `.fvmrc` 自动获取 3.50.4

### 一条命令

```bash
bash build_ios.sh
```

脚本依次执行：

1. `restore_build.sh`：还原上次构建临时改动的已跟踪文件；
2. 在仓库同级目录准备 `../flutter-piliplus`（固定 Flutter 3.50.4，不存在则浅克隆）；
3. `pwsh lib/scripts/build.ps1`：更新 `pubspec.yaml` 版本并生成 `pili_release.json`；
4. `pwsh lib/scripts/patch.ps1 iOS`：为 Flutter SDK、`material_ui` 等依赖打补丁（含本分支的 `liquid_glass.patch`）；
5. `flutter build ios --release --no-codesign --dart-define-from-file=pili_release.json`；
6. 打开 `ios/Runner.xcworkspace`。

随后在 Xcode 中选择你的 Team、填写一个对你唯一的 Bundle ID，即可运行到设备或 `Product → Archive` 归档。
如需 SideStore 等工具侧载，可将 `build/ios/iphoneos/Runner.app` 放入 `Payload/` 目录压缩为未签名 IPA。

### 注意事项

- 构建会**直接修改** `../flutter-piliplus` 这个 SDK 目录，请勿使用你日常开发用的 Flutter SDK；
- 若在解析 Swift Package 阶段报错，可先执行 `flutter config --no-enable-swift-package-manager` 后重试（本项目依赖 CocoaPods）；
- 大陆网络下克隆 Flutter SDK 或拉取依赖较慢时，请自行配置 Git 与终端的代理；
- 在 Xcode 中运行**模拟器**需使用 Debug 配置（Flutter 不支持 Release 模式运行模拟器）；真机运行或归档可使用 Release；
- 其他平台（Android/Windows/Linux/macOS）的构建方式与上游一致，请参考上游 README，本分支未做验证。

## 同步上游

`origin` 指向上游 `bggRGjQaUbCoE/PiliPlus` 时，可执行：

```bash
bash sync_upstream.sh
```

该脚本会先还原上述临时文件，再把本地提交 rebase 到最新 `origin/main`。若上游改动与本地修改冲突，脚本会中止 rebase 并恢复原状，需手动解决。

## AI 辅助开发声明

本分支的代码、脚本与文档在开发过程中使用了 AI 编程助手，主要包括 **Claude**（Anthropic）：

- 用途包括液态玻璃界面调整、Apple 风格配色与控件、iOS 构建与同步脚本、本篇 README 的撰写，以及后续由 AI 助手协助的依赖稳定性修复与文档更新；
- 所有改动均经人工审阅、在本地实际编译并在设备/模拟器上验证后才提交，作者对仓库内全部内容负责；
- Git 历史中作者为 AI 助手（如 `Claude <noreply@anthropic.com>`）的提交即属此类，保留真实作者信息以便查证；
- AI 辅助生成的代码不提供任何质量或安全担保，请自行评估后使用。

## 许可协议与合规

- 本项目（含本分支的全部修改）以 **GNU GPL v3.0** 发布，许可全文见 [LICENSE](LICENSE)。依据 GPLv3 第 5 条，修改内容已在[本分支的改动](#本分支的改动)中列明，并完整保留在 Git 历史中。
- 分发本项目的二进制产物（例如自行打包的 IPA/APK）时，须同时以 GPLv3 提供或指明对应的完整源码（即本仓库对应的提交或标签），并随附 `LICENSE` 全文。
- 不得在 GPLv3 之外附加限制（例如“禁止商用”“禁止二次分发”“仅限个人使用”）。本软件允许商用与再分发，但须遵守许可证及适用法律。
- 第三方组件：Flutter SDK 及其经补丁修改的文件遵循 BSD-3-Clause；`assets/shaders` 下的着色器遵循 MIT（见各自目录中的 LICENSE），版权归各自作者所有；`shaders/liquid_glass.frag` 为本分支新增，随本仓库以 GPLv3 发布；`third_party/piliplus_share` 为上游依赖 `piliplus_share` 的本地副本，版权归其原作者所有。
- 名称与商标：PiliPlus 名称与 logo 来自上游项目；哔哩哔哩 / bilibili 的名称、标识与内容归其权利人所有。本分支是第三方客户端，与官方无关，不提供任何官方付费内容的破解。
- 本分支的修改按“现状（AS IS）”提供，不附带任何明示或暗示的担保。

## 免责声明

- 本软件仅用于学习与技术交流，请于下载或编译后 24 小时内删除。所有 API 均收集自官方网站，本项目不提供任何破解内容。（该表述沿用上游原作者的声明与请求，不构成对 GPL-3.0 许可的额外限制。）
- 本软件与哔哩哔哩官方无关。因使用或无法使用本软件造成的任何直接或间接损失，作者不承担责任。
- 请遵守所在地区的法律法规以及哔哩哔哩的用户协议；请勿将本软件用于任何商业侵权用途。

## 问题反馈

- 由**本分支改动**引起的问题（液态玻璃界面、iOS 构建脚本等）：请在本仓库提交 Issue，并附设备型号、iOS 版本、Xcode 版本、Flutter 版本及日志；
- 与上游共有的功能问题：请优先提交至[上游仓库](https://github.com/bggRGjQaUbCoE/PiliPlus/issues)，本分支不保证逐一处理；
- 请勿将本分支的问题提交给上游；本仓库也不接受与本分支方向无关的功能定制请求。

## 致谢

- 上游项目：[bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- 上游致谢：原作者 [guozhigq/pilipala](https://github.com/guozhigq/pilipala)，上游作者 [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- 上游贡献者（如 [@My-Responsitories](https://github.com/My-Responsitories)）及全部上游 Contributors
- 依赖与资料：[bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)、[flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)、[media-kit](https://github.com/media-kit/media-kit)、[dio](https://pub.dev/packages/dio) 等

## Star History

<a href="https://star-history.dera.page/#chiyansama/Piliplus-Liquid-Glass&Date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://star-history.dera.page/svg?repos=chiyansama/Piliplus-Liquid-Glass&type=Date&theme=dark" />
   <source media="(prefers-color-scheme: light)" srcset="https://star-history.dera.page/svg?repos=chiyansama/Piliplus-Liquid-Glass&type=Date&theme=light" />
   <img alt="Star History Chart" src="https://star-history.dera.page/svg?repos=chiyansama/Piliplus-Liquid-Glass&type=Date" width="100%" />
 </picture>
</a>
