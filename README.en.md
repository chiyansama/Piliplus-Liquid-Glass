<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png" alt="PiliPlus logo">
    <h1>PiliPlus · Liquid Glass</h1>
</div>

<div align="center">

[中文](README.md) | English

![GitHub repo size](https://img.shields.io/github/repo-size/chiyansama/Piliplus-Liquid-Glass)
![GitHub Repo stars](https://img.shields.io/github/stars/chiyansama/Piliplus-Liquid-Glass)
![GitHub all releases](https://img.shields.io/github/downloads/chiyansama/Piliplus-Liquid-Glass/total)
![License](https://img.shields.io/badge/license-GPL--3.0-blue)

</div>

> [!IMPORTANT]
> **Unofficial fork notice**
> This repository is an **unofficial personal fork** of [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus), kept for personal study, daily use and code backup.
> It is not affiliated with, endorsed by, or authorised by the upstream authors or bilibili. It is not an official PiliPlus release.
> The fork applies iOS-focused “Liquid Glass” visual changes and Apple-style UI adjustments on top of upstream; they are listed in [Changes in this fork](#changes-in-this-fork).

## Overview

PiliPlus is a third-party bilibili client built with Flutter, supporting Android, iOS, iPad, Windows and Linux.

This fork is based on upstream commit [`c29576f`](https://github.com/bggRGjQaUbCoE/PiliPlus/commit/c29576f97) (2026-12-27). On top of it, it focuses on an iOS “Liquid Glass” look and Apple-style UI, and has been verified on an iOS 27.0.1 device and iOS 27.3 simulators. The changes are limited to UI appearance, login interaction, the iOS build/sync workflow and one dependency stability fix; all other features behave as upstream. See `git log --oneline c29576f..main` and `git diff c29576f..main` for the full commit list and diff.

## Screenshots (real device)

<p align="center">
  <img src="assets/screenshots/ios_glass_overview.jpg" width="100%" alt="Liquid Glass UI overview">
</p>

<p align="center">Overview captured on a physical iPhone 13 Pro Max (iOS 27.0.1). Left to right, top to bottom, each panel corresponds to one of the six screenshots below.</p>

| Screenshot | Screen and Liquid Glass feature |
| --- | --- |
| <img src="assets/screenshots/ios_login_glass_window.jpg" width="180" alt="Floating glass login window"> | **Login window**: SMS-code login in a centred glass floating window, with a Liquid Glass sliding segmented control for the login method and a floating glass tab bar at the bottom |
| <img src="assets/screenshots/ios_settings_capsule_search.jpg" width="180" alt="Settings capsule search box"> | **Settings**: glass capsule search field at the top |
| <img src="assets/screenshots/ios_search_capsule_search.jpg" width="180" alt="Search capsule search box"> | **Search**: glass capsule search field with trending searches, history and discovery |
| <img src="assets/screenshots/ios_comment_glass_menu.jpg" width="180" alt="Glass comment long-press menu"> | **Comment long-press menu**: report, copy all, free copy and save comment in a centred glass floating menu |
| <img src="assets/screenshots/ios_video_glass_actions.jpg" width="180" alt="Glass video action panel"> | **Video actions**: Watch Later, notes, offline cache, save cover, sleep timer, playback URL, reload, super resolution, player volume and CDN settings in a floating glass panel |
| <img src="assets/screenshots/ios_profile_glass_menu.jpg" width="180" alt="Glass profile menu"> | **Profile menu**: share profile, add to Home Screen, VIP experience, login devices/history, coin/experience history, fan badge and space settings in a glass dropdown menu |

## Changes in this fork

<!-- fork-release-notes:start -->
### 2.2.2-pre3-L3.0 更新

- **iOS detail polish (L2.4–L2.9)**: materialized dialogs and press feedback with Increase Contrast support (L2.4); iOS grouped settings, hiding settings overridden by the system, checkmark select dialogs and a grouped About page (L2.6, L2.7); activity indicators, zero tracking, 17pt semibold titles, hairline dividers and continuous-corner cards (L2.8); large titles and Cupertino icons generated at build time (L2.9)
- **Region-locked bangumi**: embedded mihomo outbound proxy (`third_party/pili_clash`); import a Clash subscription and, on a region error, the app tests HK/TW/MO nodes and retries the season/playurl request through the first working node while video streams stay direct (L2.5)
- **Search**: HK/TW results merged into bangumi search (L2.6)
- **Layout**: drag to resize dyn and reply layouts (`4c1b865`)
- **Upstream sync**: default download video/audio quality settings in the download panel; new `partsOnly` player repeat mode; fix duplicated SMS autofill on iOS; assorted playback, download, dynamics and login fixes
- **Dependencies**: synced to the latest upstream dependency versions
<!-- fork-release-notes:end -->


Per GPLv3, the modifications are listed explicitly below (see `git log --oneline c29576f..main` and `git diff c29576f..main` for the full diff):

### Liquid Glass UI

- **Glass floating navigation bar**: `lib/common/widgets/floating_navigation_bar.dart` now uses a frosted-glass look (backdrop blur plus border/shadow) and is **enabled by default** (upstream defaults to off). It can be turned off in *Settings → Style → Floating bottom bar (Liquid Glass)*. Shared by all platforms.
- **Native tab bar on iOS 26+**: `lib/common/widgets/native_glass_tab_bar.dart` hosts a system `UITabBar` through a PlatformView (`ios/Runner/AppDelegate.swift`), so iOS 26 and later renders the system-native Liquid Glass tab bar (including selection state and badges). On iOS 26 and earlier it falls back to the Flutter glass bar. Requires Xcode 26 or later to build.
- **Glass dialogs, sheets, FAB and SnackBar**: `lib/scripts/material/liquid_glass.patch` adds a glass surface (`lib/src/glass_surface.dart`) to `material_ui`'s `BottomSheet`, `Dialog`, `FloatingActionButton` and floating `SnackBar`: an 18px `BackdropFilter` blur with a saturation boost (close to the system tab bar), 42% background opacity and a 1px white border. It only applies on iOS to opaque backgrounds and is applied to the Pub dependency by `lib/scripts/patch.ps1 iOS` during the build. **The effect only appears after patching through the build script** — a plain `flutter run` will not include it.
- **Refracting glass shader**: `shaders/liquid_glass.frag` and `lib/scripts/material/liquid_glass_widget.patch` add `LiquidGlassWidget` to `material_ui`, sampling the content behind the glass with edge refraction and adapting glass brightness to the backdrop instead of applying a thick tint. This also fixes the black flash on presentation, broken rim highlights and faint text on glass. It keeps a Liquid Glass look on iOS versions below 26 or where the native system glass is unavailable, and is applied by `lib/scripts/patch.ps1 iOS` at build time.
- **Shared glass panel and capsule search boxes**: `lib/common/widgets/glass_panel.dart` provides reusable glass panels and capsule styles, applied to toasts, loading indicators, floating action menus, video control/danmaku panels, text input panels, capsule search boxes across search pages, and a circular glass plate behind the avatar; on iOS the login dialog is also repositioned correctly when the keyboard appears.
- **Floating login window and sliding slider**: the login page opens as a centred floating glass window (`LoginPageController.showLogin` uses `showDialog` with a glass `Dialog`) instead of navigating to a separate route. The login-method switcher is now a `CupertinoSlidingSegmentedControl` slider without icons, and follows taps as well as horizontal swipes. After a successful login, the new account is applied to every account purpose automatically.
- **Glass comment long-press menu**: in `lib/pages/video/reply/widgets/reply_item_grpc.dart`, the comment “more” menu on iOS is a floating glass action menu rather than a bottom sheet; other platforms keep the bottom sheet.
- **Image long-press card**: in `lib/common/widgets/image/image_save.dart`, the iOS save-image card uses a semi-transparent rounded card and fades in with an 18px backdrop blur and a slight scale animation, similar to the system long-press menu.
- **Continuous corners and no splash**: on iOS, dialogs, bottom sheets and popup menus use `RoundedSuperellipseBorder` continuous corners (30 for dialogs, 30 for the top of bottom sheets, 18 for popup menus); Material ink splash is disabled; checkboxes are circular.

### Apple-style colours and controls

- New “Apple system colours” switch (*Settings → Style → Apple system colours*, iOS only, on by default): uses iOS system blue/red/green, grouped greys and light/dark surface colours; when enabled, navigation-bar titles are centred and dark-mode overlays use one grey level above the background. When disabled, the colours from *App theme* are used again.
- Switches on iOS use a system-style theme (green track with a white knob when on, light grey track when off).
- **Capsule tab indicator, iOS-style sliders and capsule search tags**: `lib/common/widgets/capsule_tab_indicator.dart` replaces the tab underline on iOS with a translucent capsule highlight; `lib/utils/theme_utils.dart` configures iOS sliders with a thin track and a shadowed white knob; `lib/pages/search/widgets/search_text.dart` defaults to capsule-cornered search tags on iOS (explicitly specified corner radii are preserved).

### Default values (all remain configurable in Settings)

| Setting | Upstream default | This fork |
| --- | --- | --- |
| Floating bottom bar | Off | On |
| Hide bottom bar on home | On for mobile (hides while scrolling) | Off (bar stays visible; can still be enabled) |
| Player buffer size `bufferSize` | 4 MB | 32 MB |
| Player buffer duration `bufferSec` | 16 s | 60 s |

### Stability fixes

- **Semantics assertion / jank**: the upstream dependency `piliplus_share` has `RenderFadeImageLayout.visitChildren`, which adds or removes semantics children based on the fade alpha. With semantics enabled this trips the `!semantics.parentDataDirty` assertion every frame and floods the log, causing noticeable jank. This fork copies the dependency to `third_party/piliplus_share` and overrides it through a local path in `pubspec.yaml`'s `dependency_overrides`, so all attached children are always visited.
- **Xcode run configuration**: the `Runner` scheme keeps Debug for Run (Flutter does not support running Release builds on the simulator); `Product → Archive` still uses Release.

### iOS build

- Minimum iOS version raised from 14.0 to **15.0** (`ios/Podfile` and `project.pbxproj`).
- Three scripts added (see [Build (iOS)](#build-ios) and [Syncing with upstream](#syncing-with-upstream)):
  - `build_ios.sh`: prepares a dedicated Flutter 3.50.4 SDK, applies patches, builds an unsigned Release app and opens Xcode;
  - `restore_build.sh`: restores tracked files temporarily modified by the build (your Xcode Team and Bundle ID are preserved);
  - `sync_upstream.sh`: rebases local work onto upstream `main` while keeping local changes.

> **Tested scope**: the changes above were built and tested on iOS (device and simulator) only. Android, Windows, Linux and macOS are untested and may behave differently from upstream.

## Features (from upstream)

All features below come from the upstream project; this fork adds none besides the changes listed above. For the full checklist, screenshots and documentation, refer to the [upstream README](https://github.com/bggRGjQaUbCoE/PiliPlus/blob/main/README.md).

- Recommendations, weekly/hot videos, popular live streams, anime list; search (hot words, history, default keyword, duration filter), feeds, live sections, interactive videos, articles
- Playback: gesture controls (double-tap seek/play-pause, swipe for brightness/volume, long-press 2× speed), quality/audio-codec selection, danmaku and subtitles, high-energy progress bar, super resolution, Live Photo, resume playback, picture-in-picture
- Community and account: threaded comments, dislikes, notes, emoji and rich text, direct messages, multi-account with account purposes, reporting, triple-action animations
- Favourites and Watch Later management, offline caching, watch history, WebDAV backup and restore, SponsorBlock, AI dubbing, SuperChat
- Desktop extras: DLNA casting, Geetest/SMS login, video-to-GIF clipping, and more

## Download

[Releases](https://github.com/chiyansama/Piliplus-Liquid-Glass/releases) provides **unsigned iOS IPA** builds (e.g. `PiliPlus_ios_2.2.2-pre3-L3.0.ipa`) compiled from this fork's source, for sideloading with tools such as SideStore. Each IPA is published together with its corresponding source commit under GPLv3 (see [License and compliance](#license-and-compliance)).

Release versions follow `<upstream official version>-L<major>.<minor>`, where `L` stands for Liquid Glass. Regular small updates only bump the minor number (e.g. `L1.2` → `L1.3`), while a substantial release bumps the major number (e.g. `L1.3` → `L2.0`). For example, `2.2.2-pre3-L3.0` is a Liquid Glass release of this fork based on upstream `2.2.2-pre3`; the IPA is named `PiliPlus_ios_<version>.ipa`. Because iOS only accepts dot-separated numeric version strings, the in-app version (`CFBundleShortVersionString` and `CFBundleVersion`) uses the corresponding numeric form: `2.2.2-pre3-L3.0` corresponds to `2.2.2.3.0`.

The Releases page keeps **the current and the previous version** (removing the oldest one whenever a new version is published) to make downgrading easier; older builds can be obtained from upstream Releases or by building locally.

To build and sign the app yourself, follow the instructions below. For official upstream builds, see [upstream Releases](https://github.com/bggRGjQaUbCoE/PiliPlus/releases).

## Build (iOS)

### Requirements

- macOS with Xcode 26 or later (the native iOS 26 Liquid Glass tab bar needs the newer SDK; older Xcode still builds, but iOS 26 will not get the native tab bar)
- CocoaPods, PowerShell (`pwsh`), Git and network access
- Flutter does **not** need to be installed: the script fetches version 3.50.4 as pinned in `.fvmrc`

### One command

```bash
bash build_ios.sh
```

The script performs the following steps:

1. `restore_build.sh` restores tracked files changed by the previous build;
2. prepares `../flutter-piliplus` next to the repository (Flutter 3.50.4, shallow-cloned on first run);
3. `pwsh lib/scripts/build.ps1` updates the version in `pubspec.yaml` and generates `pili_release.json`;
4. `pwsh lib/scripts/patch.ps1 iOS` patches the Flutter SDK and Pub dependencies, including this fork's `liquid_glass.patch`;
5. `flutter build ios --release --no-codesign --dart-define-from-file=pili_release.json`;
6. opens `ios/Runner.xcworkspace`.

Then pick your Team in Xcode, set a Bundle ID that is unique to you, and run on a device or use `Product → Archive`.
To sideload with tools such as SideStore, put `build/ios/iphoneos/Runner.app` into a `Payload/` folder and zip it as an unsigned IPA.

### Notes

- The build **modifies** the `../flutter-piliplus` SDK in place; do not point it at your everyday Flutter installation;
- If the build fails while resolving Swift packages, run `flutter config --no-enable-swift-package-manager` and retry (this project uses CocoaPods);
- If cloning the Flutter SDK or fetching dependencies is slow on your network, configure a proxy for Git and your shell;
- Running on the **simulator** from Xcode requires the Debug configuration (Flutter does not support Release on simulators); physical devices and archives can use Release;
- Other platforms (Android/Windows/Linux/macOS) build the same way as upstream; see the upstream README. This fork has not verified them.

## Syncing with upstream

When `origin` points to `bggRGjQaUbCoE/PiliPlus`, run:

```bash
bash sync_upstream.sh
```

The script restores the temporary files listed above and rebases local commits onto the latest `origin/main`. If upstream conflicts with local changes, the rebase is aborted and the working tree is restored; resolve it manually.

## AI-assisted development notice

AI coding assistants were used while developing this fork's code, scripts and documentation, mainly **Claude** (Anthropic):

- They were used for the Liquid Glass UI adjustments, Apple-style colours and controls, the iOS build/sync scripts, this README, and later AI-assisted dependency stability fixes and documentation updates;
- Every change was reviewed by a human, built locally, and verified on a device/simulator before being committed; the author is responsible for all content in this repository;
- Commits in Git history whose author is an AI assistant (e.g. `Claude <noreply@anthropic.com>`) are such changes; the real author is recorded for transparency;
- AI-assisted code comes with no warranty of quality or security — evaluate it yourself before use.

## License and compliance

- This project, including all changes in this fork, is released under the **GNU GPL v3.0**; the full text is in [LICENSE](LICENSE). As required by GPLv3 section 5, the modifications are listed in [Changes in this fork](#changes-in-this-fork) and kept in the Git history.
- When distributing binaries (for example a self-built IPA/APK), you must also provide or point to the complete corresponding source under GPLv3 (the matching commit or tag of this repository) together with the full `LICENSE` text.
- No restrictions beyond GPLv3 may be added (such as “non-commercial use only”, “no redistribution”, or “personal use only”). Commercial use and redistribution are permitted under the license, subject to applicable law.
- Third-party components: the Flutter SDK and the files modified by its patches are under BSD-3-Clause; shaders in `assets/shaders` are under MIT (see the LICENSE file in each directory), copyright of their respective authors; `shaders/liquid_glass.frag` was added by this fork and is released under GPLv3 with this repository; `third_party/piliplus_share` is a local copy of the upstream dependency `piliplus_share`, copyright of its original authors.
- Names and trademarks: the PiliPlus name and logo come from the upstream project; the bilibili name, marks and content belong to their respective owners. This fork is a third-party client, is not affiliated with bilibili, and provides no cracking of paid or membership content.
- The modifications in this fork are provided “AS IS”, without warranty of any kind, express or implied.

## Disclaimer

- This software is for study and technical exchange only; please delete it within 24 hours of downloading or building it. All APIs are collected from official websites; this project provides no cracked content. (This wording follows the original author's statement and is not an additional restriction on the GPL-3.0 license.)
- This software is not affiliated with bilibili. The author is not liable for any direct or indirect loss arising from the use of, or inability to use, this software.
- Please comply with the laws of your jurisdiction and bilibili's Terms of Service; do not use this software for commercial infringement.

## Issues

- For issues caused by **this fork's changes** (Liquid Glass UI, iOS build scripts, etc.): open an issue in this repository and include your device model, iOS version, Xcode version, Flutter version and logs;
- For issues shared with upstream: please report them to the [upstream repository](https://github.com/bggRGjQaUbCoE/PiliPlus/issues) first; this fork does not guarantee handling them;
- Do not report this fork's issues to upstream, and please do not request unrelated feature customisations here.

## Acknowledgements

- Upstream project: [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- Upstream credits: original author [guozhigq/pilipala](https://github.com/guozhigq/pilipala), upstream author [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- Upstream contributors (e.g. [@My-Responsitories](https://github.com/My-Responsitories)) and all upstream contributors
- Dependencies and references: [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect), [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer), [media-kit](https://github.com/media-kit/media-kit), [dio](https://pub.dev/packages/dio) and others

## Star History

<a href="https://star-history.dera.page/#chiyansama/Piliplus-Liquid-Glass&Date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://star-history.dera.page/svg?repos=chiyansama/Piliplus-Liquid-Glass&type=Date&theme=dark" />
   <source media="(prefers-color-scheme: light)" srcset="https://star-history.dera.page/svg?repos=chiyansama/Piliplus-Liquid-Glass&type=Date&theme=light" />
   <img alt="Star History Chart" src="https://star-history.dera.page/svg?repos=chiyansama/Piliplus-Liquid-Glass&type=Date" width="100%" />
 </picture>
</a>
