<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png" alt="PiliPlus logo">
    <h1>PiliPlus · Liquid Glass</h1>
    <p>为 iOS 打造的液态玻璃（Liquid Glass）与 Apple 风格界面分支</p>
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
> 本分支在 iOS 上提供液态玻璃界面、Apple 风格控件与港澳台番剧解锁等改动，逐项列于[本分支改动](#本分支改动)。

## 简介

PiliPlus 是一个使用 Flutter 开发的第三方哔哩哔哩客户端，支持 Android、iOS、Pad、Windows 与 Linux。

本分支基于上游 `2.2.2-pre3`（同步至上游提交 [`c7f7090`](https://github.com/bggRGjQaUbCoE/PiliPlus/commit/c7f709048142fc013c8f8207231f8a19a5e828f1)，2027-01-02）。在保留上游全部功能的基础上，本分支为 iOS 加入了液态玻璃（Liquid Glass）界面、Apple 风格控件与排版、内置 mihomo 代理解锁港澳台番剧等功能，并提供未签名 IPA 的构建与 SideStore 侧载发布流程。所有改动均已在 iPhone 13 Pro Max（iOS 27.0.1）真机上验证，完整差异见 `git log --oneline c7f7090..main` 与 `git diff c7f7090..main`。

## 实机截图

以下截图均在 iPhone 13 Pro Max（iOS 27.0.1）上实机截取。

### 主界面

| 首页 | 设置 |
|:---:|:---:|
| <img src="assets/screenshots/ios_home_feed.jpg" width="300" alt="首页推荐信息流"> | <img src="assets/screenshots/ios_settings.jpg" width="300" alt="设置页"> |
| **首页**：推荐信息流；常驻的悬浮液态玻璃底栏，14pt 连续圆角卡片，苹果原生配色与胶囊 Tab 指示器 | **设置**：iOS 大标题 + 分组卡片列表，Cupertino 图标，自动隐藏 iOS 上被固定样式覆盖的选项 |

### 液态玻璃浮层

| 登录浮窗 | 视频更多操作 | 个人主页菜单 |
|:---:|:---:|:---:|
| <img src="assets/screenshots/ios_login_glass_window.jpg" width="210" alt="登录玻璃浮窗"> | <img src="assets/screenshots/ios_video_glass_actions.jpg" width="210" alt="视频更多操作玻璃面板"> | <img src="assets/screenshots/ios_profile_glass_menu.jpg" width="210" alt="个人主页玻璃菜单"> |
| **登录浮窗**：居中玻璃浮窗，密码 / 短信 / 扫码 / Cookie 四段式滑轨切换，底部悬浮玻璃底栏 | **视频更多操作**：稍后再看、笔记、离线缓存、保存封面、定时关闭、播放地址、重载、超分辨率、音量与 CDN 设置 | **个人主页菜单**：分享主页、添加至桌面、大会员经验、登录设备 / 记录、硬币 / 经验记录、粉丝勋章、空间设置 |

### 港澳台解锁

| 港澳台解锁 | 番剧搜索 |
|:---:|:---:|
| <img src="assets/screenshots/ios_region_unlock.jpg" width="300" alt="港澳台解锁设置页"> | <img src="assets/screenshots/ios_bangumi_search.jpg" width="300" alt="番剧搜索港澳台结果"> |
| **港澳台解锁**：设置入口，开启内置代理、填写 Clash 订阅链接、导入 / 更新订阅、测试港澳台节点 | **番剧搜索**：直连与代理并发请求并合并结果，带「仅限港澳台地区」标注的条目可配合内置代理解锁观看 |

## 本分支改动

<!-- fork-release-notes:start -->
### 2.2.2-pre3-L3.1 更新

- **地区限制体验**：番剧接口返回 `AreaLimitPanel` 时给出「抱歉，你所在的地区无法观看此内容」提示，并自动触发内置代理换节点重试，不再直接显示原始数据
- **番剧搜索**：直连与代理并发请求，代理设 8 秒超时，避免拖慢整体搜索
- **内置代理**：节点测速超时缩短到 3 秒并复用测速结果，失败后清空缓存以便下次重新测速
- **性能**：液态玻璃着色器内部提前返回像素（输出不变）；iOS 信息流卡片与分组行减少裁剪开销；信息流卡片改用 14pt 普通圆角
- **开发**：Xcode Run 默认使用 Release 配置
<!-- fork-release-notes:end -->

依据 GPLv3，修改内容逐项说明如下（完整差异见 `git log --oneline c7f7090..main` 与 `git diff c7f7090..main`）：

### 液态玻璃界面

- **悬浮玻璃底栏**：磨砂玻璃质感（背景模糊 + 描边 / 阴影），**默认开启**，可在「设置 → 样式 → 悬浮底栏（液态玻璃）」中关闭；各平台通用。
- **iOS 26+ 原生底栏**：`lib/common/widgets/native_glass_tab_bar.dart` 通过 PlatformView 承载系统 `UITabBar`，在 iOS 26 及以上获得原生液态玻璃外观（含选中态与角标），iOS 26 以下回退为 Flutter 玻璃底栏。
- **玻璃弹窗、底部面板、FAB 与 SnackBar**：构建期补丁 `lib/scripts/material/liquid_glass.patch` 为 `material_ui` 的 `BottomSheet`、`Dialog`、`FloatingActionButton` 与浮动 `SnackBar` 增加玻璃表面（18px 背景模糊 + 饱和度提升、42% 底色不透明度、1px 白色描边），仅 iOS 且底色不透明时生效。**必须经 `patch.ps1 iOS` 构建后才会生效**，直接 `flutter run` 不包含该补丁。
- **折射玻璃与材质化动效**：新增 `shaders/liquid_glass.frag` 与 `LiquidGlassWidget`，对玻璃背后的画面做边缘折射采样并按背景亮度自适应明暗，修复弹窗黑屏闪烁、边缘高光断裂与文字发灰。L2.4 起 iOS 弹窗出现时保持不透明并放大（避免玻璃采样不到背景），系统开启「增强对比度」时改用近实心描边表面。
- **通用玻璃面板**：`lib/common/widgets/glass_panel.dart` 统一提供玻璃面板与胶囊样式，覆盖 Toast、加载指示、悬浮操作菜单、播放器控制 / 弹幕面板、文本输入面板、各搜索页胶囊搜索框以及头像背后的圆形玻璃底板；iOS 登录弹窗在键盘弹出时自动修正位置。
- **登录浮窗与滑轨滑块**：登录改为居中的玻璃浮窗，登录方式切换为无图标 `CupertinoSlidingSegmentedControl`（密码 / 短信 / 扫码 / Cookie），支持点击与横向滑动；登录成功后新账号自动用于全部账号用途。
- **玻璃菜单与长按卡片**：iOS 评论「更多」改为浮动玻璃菜单；图片长按保存卡片为半透明圆角卡片，背景 18px 模糊并伴随轻微缩放。
- **连续圆角与去水波纹**：iOS 对话框、底部面板、弹出菜单使用 `RoundedSuperellipseBorder` 连续圆角（30 / 顶部 30 / 18）；关闭 Material 水波纹；勾选框改为圆形；卡片使用 16pt 连续圆角、零阴影。

### Apple 风格界面

- **苹果原生配色**：「设置 → 样式 → 苹果原生配色」（仅 iOS，默认开启）：使用 iOS 系统蓝 / 红 / 绿、分组灰与深浅表面色；开启时导航栏标题居中，深色模式浮层比背景亮一级；关闭并重启后可回退到「应用主题」中的配色。
- **系统风格控件**：绿色轨道系统开关、细轨道带阴影白钮滑块、半透明胶囊 Tab 指示器（`lib/common/widgets/capsule_tab_indicator.dart`）、胶囊搜索标签与勾选式选择对话框。
- **iOS 排版细节**：17pt semibold 导航栏标题、零字距、0.5px 细分隔线、`CupertinoActivityIndicator` 加载与下拉刷新指示器。
- **大标题与分组设置**：设置、关于、港澳台解锁等页面采用 iOS 大标题（`lib/common/widgets/grouped_list.dart`）与分组卡片列表；隐藏 iOS 上被固定样式覆盖的选项；关于页分组展示。
- **Cupertino 图标**：`tool/apple_icons.py` 在构建时把 `lib/` 中的 Material 图标替换为 Cupertino 图标（未收录的保持原样），仓库源码不做改动，`restore_build.sh` 负责还原。

### 港澳台解锁（内置代理）

- **内置 mihomo 内核**：`third_party/pili_clash` 用 Go 将 [mihomo](https://github.com/Metacubex/mihomo) 编译为 `PiliClashCore.xcframework`，Dart 侧由 `lib/services/clash_service.dart` 调用；订阅与节点只保存在本机。
- **设置页**：「设置 → 其它设置 → 港澳台解锁（内置代理）」（`lib/pages/setting/pages/clash_setting.dart`），可启用内置代理、填写 Clash 订阅链接、导入 / 更新订阅与测试港澳台节点。
- **地区限制重试**：番剧 / 播放地址接口返回 `AreaLimitPanel` 时提示「抱歉，你所在的地区无法观看此内容」，自动测速港澳台节点并使用首个可用节点重试；视频流保持直连。
- **港澳台搜索合并**：番剧搜索同时请求直连与代理（代理超时 8 秒），合并含「仅限港澳台地区」的结果。
- **节点测速**：单节点超时 3 秒并复用测速结果，全部失败后清空缓存以便下次重新测速。

> [!WARNING]
> 使用代理观看地区限定内容可能违反哔哩哔哩的用户协议并有账号风控风险，App 内亦有相同提示，请自行评估。

### 性能与稳定性

- **语义断言卡顿修复**：将上游依赖 `piliplus_share` 复制到 `third_party/piliplus_share` 并通过 `dependency_overrides` 以本地路径覆盖，`RenderFadeImageLayout.visitChildren` 始终访问全部已挂载子节点，修复每帧 `!semantics.parentDataDirty` 断言与日志刷屏导致的卡顿。
- **渲染优化**：液态玻璃着色器内部提前返回（输出不变）；iOS 信息流卡片与分组行减少裁剪开销。
- **Xcode 运行配置**：`Runner` scheme 的 Run 默认使用 Release；在模拟器中运行需手动切换为 Debug（Flutter 不支持 Release 模式运行模拟器），`Product → Archive` 保持 Release。

### 默认值调整（均可在设置中修改）

| 项目 | 上游默认 | 本分支默认 |
| --- | --- | --- |
| 悬浮底栏 | 关闭 | 开启 |
| 首页底栏收起 | 移动端开启（滚动时收起） | 关闭（底栏常驻，仍可手动开启） |
| 播放缓冲大小 `bufferSize` | 4 MB | 32 MB |
| 播放缓冲时长 `bufferSec` | 16 s | 60 s |

### 版本与更新

- **版本显示**：关于页显示本分支发布名（如 `2.2.2-pre3-L3.1`），与 GitHub Release tag 一致；iOS 系统版本号使用纯数字格式（`CFBundleShortVersionString` / `CFBundleVersion` 如 `2.2.2.3.1`）。
- **更新检查**：先检查本分支 GitHub Releases，有新版本时提示并跳转发布页；否则检查上游是否晚于上次同步的提交时间（`UPSTREAM_BASE_TIME`），仅提示等待同步。
- **iOS 构建脚本**：`build_ios.sh`、`restore_build.sh`、`sync_upstream.sh`，最低系统版本提升至 **iOS 15.0**（详见[构建（iOS）](#构建ios)与[同步上游](#同步上游)）。

> **验证范围**：以上改动主要面向 iOS，已在 iPhone 13 Pro Max（iOS 27.0.1）真机验证；Android、Windows、Linux、macOS 未做验证，行为可能与上游不同。

## 功能特性（来自上游）

除上述改动外，其余功能均来自上游项目；完整清单与说明请以[上游 README](https://github.com/bggRGjQaUbCoE/PiliPlus/blob/main/README.md) 为准。

- 推荐视频、最热、热门直播、番剧列表；搜索（热搜、历史、默认搜索词、时长筛选）、动态、直播分区、互动视频、专栏
- 视频播放：手势操作（双击快进 / 暂停、滑动调亮度音量、长按倍速等）、画质 / 音质 / 解码选择、弹幕与字幕、高能进度条、超分辨率、Live Photo、记忆播放、画中画
- 社区与账号：评论楼中楼、点踩、笔记、表情与富文本、私信、多账号与账号用途切换、动态 / 评论 / 视频举报、三连与投币动画
- 收藏夹与稍后再看管理、离线缓存、观看记录、WebDAV 备份与恢复、SponsorBlock、AI 原声翻译、SuperChat
- 桌面端附加能力：DLNA 投屏、极验 / 短信登录、视频截取动图等

## 下载

本仓库的 [Releases](https://github.com/chiyansama/Piliplus-Liquid-Glass/releases) 提供由本分支源码编译的 **iOS 未签名 IPA**（如 `PiliPlus_ios_2.2.2-pre3-L3.1.ipa`），可用于 SideStore 等工具侧载；IPA 与对应源码提交一同发布，遵循 GPLv3（见[许可协议与合规](#许可协议与合规)）。

发布版本号格式为 `<上游官方版本号>-L<主版本>.<小版本>`，其中 `L` 代表 Liquid Glass（液态玻璃）；常规小更新只递增小版本（如 `L1.2` → `L1.3`），改动较多的大版本更新才递增主版本（如 `L1.3` → `L2.0`）。例如 `2.2.2-pre3-L3.1` 表示基于上游 `2.2.2-pre3` 的本分支液态玻璃发布，IPA 文件名为 `PiliPlus_ios_<版本号>.ipa`。由于 iOS 仅接受纯数字点分的版本号，App 内部版本号（`CFBundleShortVersionString` 与 `CFBundleVersion`）按对应数字格式写入，如 `2.2.2-pre3-L3.1` 对应 `2.2.2.3.1`。

Releases 页面同时保留**当前版本与上一版本**两个 IPA（每次发布新版本时移除更早的那个），方便回退；更早的版本由上游 Releases 或自行编译获得。

如需自行编译或交由 App Store 签名分发，请按下方说明构建。如需上游官方发布的安装包，请前往[上游 Releases](https://github.com/bggRGjQaUbCoE/PiliPlus/releases)。

## 构建（iOS）

### 环境要求

- macOS 与 Xcode 26 或更高版本（iOS 26 原生液态玻璃依赖新版 SDK；旧版 Xcode 仍可编译，但 iOS 26 上拿不到系统原生底栏）
- CocoaPods、PowerShell（`pwsh`）、Go（编译内置 mihomo 内核）、Git，以及可用的网络
- Flutter **不需要**预先安装：脚本会按 `.fvmrc` 自动获取 3.50.4

### 一条命令

```bash
bash build_ios.sh
```

脚本依次执行：

1. `restore_build.sh`：还原上次构建临时改动的已跟踪文件；
2. 在仓库同级目录准备 `../flutter-piliplus`（固定 Flutter 3.50.4，不存在则浅克隆）；
3. `pwsh lib/scripts/build.ps1`：更新 `pubspec.yaml` 版本并生成 `pili_release.json`；
4. `pwsh lib/scripts/patch.ps1 iOS`：拉取依赖，并为 Flutter SDK、`material_ui` 等依赖打补丁（含本分支的 `liquid_glass.patch`）；
5. `python3 tool/apple_icons.py`：构建时把 Material 图标替换为 Cupertino 图标；
6. `bash third_party/pili_clash/build.sh`：编译 mihomo 内核 `PiliClashCore.xcframework`；
7. `flutter build ios --release --no-codesign --dart-define-from-file=pili_release.json --no-pub`；
8. 打开 `ios/Runner.xcworkspace`。

随后在 Xcode 中选择你的 Team、填写一个对你唯一的 Bundle ID，即可运行到设备或 `Product → Archive` 归档。
如需 SideStore 等工具侧载，可将 `build/ios/iphoneos/Runner.app` 放入 `Payload/` 目录压缩为未签名 IPA（内嵌 framework 需先 `codesign --force --sign -`）。

### 注意事项

- 构建会**直接修改** `../flutter-piliplus` 这个 SDK 目录，请勿使用你日常开发用的 Flutter SDK；
- 首次构建需联网拉取 Flutter、Dart 依赖与 Go 模块；大陆网络下较慢时请自行配置 Git、终端与 Go 模块代理；
- 若在解析 Swift Package 阶段报错，可先执行 `flutter config --no-enable-swift-package-manager` 后重试（本项目依赖 CocoaPods）；
- 在 Xcode 中运行**模拟器**需手动把 Run 配置切回 Debug（Flutter 不支持 Release 模式运行模拟器）；真机运行或归档可使用 Release；
- 其他平台（Android / Windows / Linux / macOS）的构建方式与上游一致，请参考上游 README，本分支未做验证。

## 同步上游

`origin` 指向上游 `bggRGjQaUbCoE/PiliPlus` 时，可执行：

```bash
bash sync_upstream.sh
```

该脚本会先还原构建过程临时改动的文件，再把本地提交 rebase 到最新 `origin/main`，并把 `UPSTREAM_BASE_TIME` 更新为上游提交时间。若上游改动与本地修改冲突，脚本会中止 rebase 并恢复原状，需手动解决。

## AI 辅助开发声明

本分支的代码、脚本与文档在开发过程中使用了 AI 编程助手，主要包括 **Claude**（Anthropic）：

- 用途包括液态玻璃界面调整、Apple 风格配色与控件、港澳台解锁代理、iOS 构建与同步脚本、本篇 README 的撰写与整理，以及后续由 AI 助手协助的依赖稳定性修复与文档更新；
- 所有改动均经人工审阅、在本地实际编译并在设备 / 模拟器上验证后才提交，作者对仓库内全部内容负责；
- Git 历史中作者为 AI 助手（如 `Claude <noreply@anthropic.com>`）的提交即属此类，保留真实作者信息以便查证；
- AI 辅助生成的代码不提供任何质量或安全担保，请自行评估后使用。

## 许可协议与合规

- 本项目（含本分支的全部修改）以 **GNU GPL v3.0** 发布，许可全文见 [LICENSE](LICENSE)。依据 GPLv3 第 5 条，修改内容已在[本分支改动](#本分支改动)中列明，并完整保留在 Git 历史中。
- 分发本项目的二进制产物（例如自行打包的 IPA / APK）时，须同时以 GPLv3 提供或指明对应的完整源码（即本仓库对应的提交或标签），并随附 `LICENSE` 全文。
- 不得在 GPLv3 之外附加限制（例如“禁止商用”“禁止二次分发”“仅限个人使用”）。本软件允许商用与再分发，但须遵守许可证及适用法律。
- 第三方组件：Flutter SDK 及其经补丁修改的文件遵循 BSD-3-Clause；`assets/shaders` 下的着色器遵循 MIT（见各自目录中的 LICENSE），版权归各自作者所有；`shaders/liquid_glass.frag` 为本分支新增，随本仓库以 GPLv3 发布；`third_party/piliplus_share` 为上游依赖 `piliplus_share` 的本地副本，版权归其原作者所有；`third_party/pili_clash` 封装 [mihomo](https://github.com/Metacubex/mihomo) 内核（GPL-3.0），版权归其作者所有。
- 名称与商标：PiliPlus 名称与 logo 来自上游项目；哔哩哔哩 / bilibili 的名称、标识与内容归其权利人所有。本分支是第三方客户端，与官方无关，不提供任何官方付费内容的破解。
- 本分支的修改按“现状（AS IS）”提供，不附带任何明示或暗示的担保。

## 免责声明

- 本软件仅用于学习与技术交流，请于下载或编译后 24 小时内删除。所有 API 均收集自官方网站，本项目不提供任何破解内容。（该表述沿用上游原作者的声明与请求，不构成对 GPL-3.0 许可的额外限制。）
- 本软件与哔哩哔哩官方无关。因使用或无法使用本软件造成的任何直接或间接损失，作者不承担责任。
- 请遵守所在地区的法律法规以及哔哩哔哩的用户协议；请勿将本软件用于任何商业侵权用途。

## 问题反馈

- 由**本分支改动**引起的问题（液态玻璃界面、港澳台解锁、iOS 构建脚本等）：请在本仓库提交 Issue，并附设备型号、iOS 版本、Xcode 版本、Flutter 版本及日志；
- 与上游共有的功能问题：请优先提交至[上游仓库](https://github.com/bggRGjQaUbCoE/PiliPlus/issues)，本分支不保证逐一处理；
- 请勿将本分支的问题提交给上游；本仓库也不接受与本分支方向无关的功能定制请求。

## 致谢

- 上游项目：[bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- 上游致谢：原作者 [guozhigq/pilipala](https://github.com/guozhigq/pilipala)，上游作者 [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- 内置代理：[Metacubex/mihomo](https://github.com/Metacubex/mihomo)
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
