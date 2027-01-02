<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png" alt="PiliPlus logo">
    <h1>PiliPlus · Liquid Glass</h1>
    <p>An iOS-focused Liquid Glass and Apple-style UI fork</p>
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
> The fork brings Liquid Glass UI, Apple-style controls and region-locked bangumi unlocking to iOS; see [Changes in this fork](#changes-in-this-fork) for the full list.

## Overview

PiliPlus is a third-party bilibili client built with Flutter, supporting Android, iOS, iPad, Windows and Linux.

This fork is based on upstream `2.2.2-pre3` (synced to upstream commit [`c7f7090`](https://github.com/bggRGjQaUbCoE/PiliPlus/commit/c7f709048142fc013c8f8207231f8a19a5e828f1), 2027-01-02). While keeping all upstream features, it adds a Liquid Glass look, Apple-style controls and typography, and a built-in mihomo proxy for region-locked bangumi on iOS, together with an unsigned IPA build and SideStore sideloading workflow. All changes have been verified on an iPhone 13 Pro Max (iOS 27.0.1). See `git log --oneline c7f7090..main` and `git diff c7f7090..main` for the full diff.

## Screenshots (real device)

All screenshots were captured on an iPhone 13 Pro Max (iOS 27.0.1).

### Main screens

| Home | Settings |
|:---:|:---:|
| <img src="assets/screenshots/ios_home_feed.jpg" width="300" alt="Home recommendation feed"> | <img src="assets/screenshots/ios_settings.jpg" width="300" alt="Settings screen"> |
| **Home**: recommendation feed with a persistent floating Liquid Glass tab bar, 14pt continuous-corner cards, Apple system colours and a capsule tab indicator | **Settings**: iOS large title with grouped cards, Cupertino icons, and options overridden on iOS hidden automatically |

### Liquid Glass overlays

| Login window | Video actions | Profile menu |
|:---:|:---:|:---:|
| <img src="assets/screenshots/ios_login_glass_window.jpg" width="210" alt="Floating glass login window"> | <img src="assets/screenshots/ios_video_glass_actions.jpg" width="210" alt="Glass video action panel"> | <img src="assets/screenshots/ios_profile_glass_menu.jpg" width="210" alt="Glass profile menu"> |
| **Login window**: centred glass sheet with a four-way sliding control (password / SMS / QR / cookie) and a floating glass tab bar | **Video actions**: Watch Later, notes, offline cache, save cover, sleep timer, playback URL, reload, super resolution, volume and CDN settings | **Profile menu**: share profile, add to Home Screen, VIP experience, login devices / history, coin / experience history, fan badge and space settings |

### Region-locked bangumi

| Region unlock | Bangumi search |
|:---:|:---:|
| <img src="assets/screenshots/ios_region_unlock.jpg" width="300" alt="Region unlock settings"> | <img src="assets/screenshots/ios_bangumi_search.jpg" width="300" alt="Bangumi search with region-locked results"> |
| **Region unlock**: settings page to enable the built-in proxy, enter a Clash subscription URL, import / update the subscription and test HK / TW / MO nodes | **Bangumi search**: direct and proxied requests run concurrently and merge results; entries marked “HK/TW/MO only” can be unlocked with the built-in proxy |

## Changes in this fork

<!-- fork-release-notes:start -->
### 2.2.2-pre3-L3.1 更新

- **Region-limit UX**: when the bangumi API returns an `AreaLimitPanel`, show a clear region-restriction message and automatically retry through the built-in proxy with the next node instead of dumping raw data
- **Bangumi search**: direct and proxied requests now run concurrently, with an 8-second timeout on the proxy path
- **Built-in proxy**: node latency tests time out at 3 seconds and results are reused; the cache is cleared after all nodes fail so the next attempt retests
- **Performance**: early pixel return inside the liquid-glass shader (identical output); less clipping work for iOS feed cards and grouped rows; feed cards use a 14pt regular rounded rectangle
- **Development**: Xcode Run defaults to the Release configuration
<!-- fork-release-notes:end -->

Per GPLv3, the modifications are listed explicitly below (see `git log --oneline c7f7090..main` and `git diff c7f7090..main` for the full diff):

### Liquid Glass UI

- **Glass floating navigation bar**: frosted-glass look (backdrop blur plus border / shadow), **enabled by default**; can be turned off in *Settings → Style → Floating bottom bar (Liquid Glass)*. Shared by all platforms.
- **Native tab bar on iOS 26+**: `lib/common/widgets/native_glass_tab_bar.dart` hosts a system `UITabBar` through a PlatformView, giving the system-native Liquid Glass look (including selection state and badges) on iOS 26 and later; on older iOS it falls back to the Flutter glass bar.
- **Glass dialogs, sheets, FAB and SnackBar**: the build-time patch `lib/scripts/material/liquid_glass.patch` adds a glass surface to `material_ui`'s `BottomSheet`, `Dialog`, `FloatingActionButton` and floating `SnackBar` (18px backdrop blur with a saturation boost, 42% background opacity, 1px white border). It only applies on iOS to opaque backgrounds. **The effect only appears after building with `patch.ps1 iOS`** — a plain `flutter run` will not include the patch.
- **Refracting glass and materialize transition**: `shaders/liquid_glass.frag` and `LiquidGlassWidget` sample the backdrop behind the glass with edge refraction and adapt glass brightness to it, fixing the black flash on presentation, broken rim highlights and faint text. Since L2.4, iOS dialogs appear at full opacity and grow in (glass cannot sample a fading backdrop), and fall back to a near-solid outlined surface when “Increase Contrast” is enabled.
- **Shared glass panels**: `lib/common/widgets/glass_panel.dart` provides reusable glass panels and capsule styles for toasts, loading indicators, floating action menus, player control / danmaku panels, text input panels, capsule search boxes across search pages, and the circular glass plate behind the avatar; the iOS login dialog is repositioned correctly when the keyboard appears.
- **Floating login window and sliding control**: login opens as a centred glass sheet with a `CupertinoSlidingSegmentedControl` without icons (password / SMS / QR / cookie) that supports taps and horizontal swipes; after a successful login the new account is applied to every account purpose automatically.
- **Glass menus and long-press card**: the iOS comment “more” menu is a floating glass menu; the iOS save-image card is a semi-transparent rounded card with an 18px backdrop blur and a slight scale animation.
- **Continuous corners and no splash**: on iOS, dialogs, bottom sheets and popup menus use `RoundedSuperellipseBorder` continuous corners (30 / 30 top / 18); Material ink splash is disabled; checkboxes are circular; cards use 16pt continuous corners with no shadow.

### Apple-style UI

- **Apple system colours**: *Settings → Style → Apple system colours* (iOS only, on by default) uses iOS system blue / red / green, grouped greys and light / dark surface colours; navigation-bar titles are centred and dark-mode overlays use one grey level above the background. Turn it off and restart to use the colours from *App theme* again.
- **System-style controls**: system switches with a green track, thin-track sliders with a shadowed white knob, translucent capsule tab indicators (`lib/common/widgets/capsule_tab_indicator.dart`), capsule search tags and checkmark select dialogs.
- **iOS typography details**: 17pt semibold navigation-bar titles, zero letter spacing, 0.5px hairlines, and `CupertinoActivityIndicator` for loading and pull-to-refresh.
- **Large titles and grouped settings**: Settings, About and Region unlock use iOS large titles (`lib/common/widgets/grouped_list.dart`) and grouped cards; options overridden by fixed iOS styling are hidden; the About page is grouped.
- **Cupertino icons**: `tool/apple_icons.py` replaces Material icons in `lib/` with Cupertino icons at build time (unmapped icons stay unchanged); the tracked source is not modified, and `restore_build.sh` restores it.

### Region-locked bangumi (built-in proxy)

- **Built-in mihomo core**: `third_party/pili_clash` compiles [mihomo](https://github.com/Metacubex/mihomo) into `PiliClashCore.xcframework` with Go; Dart calls it through `lib/services/clash_service.dart`. Subscriptions and nodes stay on the device.
- **Settings page**: *Settings → Other → Region unlock (built-in proxy)* (`lib/pages/setting/pages/clash_setting.dart`) lets you enable the proxy, enter a Clash subscription URL, import / update it and test HK / TW / MO nodes.
- **Region-limit retry**: when the bangumi / playurl API returns an `AreaLimitPanel`, the app shows “Sorry, this content is not available in your region” and automatically tests HK / TW / MO nodes and retries through the first working node; video streams stay direct.
- **Merged HK/TW/MO search**: bangumi search requests direct and proxy concurrently (8-second proxy timeout) and merges results marked “HK/TW/MO only”.
- **Node latency tests**: each node times out at 3 seconds and results are reused; after all nodes fail the cache is cleared so the next attempt retests.

> [!WARNING]
> Using a proxy to watch region-restricted content may violate bilibili's terms of service and risks account penalties. The app shows the same warning; proceed at your own risk.

### Performance and stability

- **Semantics assertion / jank fix**: the upstream dependency `piliplus_share` is copied to `third_party/piliplus_share` and overridden by a local path in `dependency_overrides`; `RenderFadeImageLayout.visitChildren` now always visits all attached children, fixing the per-frame `!semantics.parentDataDirty` assertion and log flooding that caused noticeable jank.
- **Rendering**: the liquid-glass shader returns early inside the shader (identical output); iOS feed cards and grouped rows do less clipping work.
- **Xcode run configuration**: the `Runner` scheme runs Release by default; switch Run back to Debug for the simulator (Flutter does not support Release on simulators); `Product → Archive` stays Release.

### Default values (all remain configurable in Settings)

| Setting | Upstream default | This fork |
| --- | --- | --- |
| Floating bottom bar | Off | On |
| Hide bottom bar on home | On for mobile (hides while scrolling) | Off (bar stays visible; can still be enabled) |
| Player buffer size `bufferSize` | 4 MB | 32 MB |
| Player buffer duration `bufferSec` | 16 s | 60 s |

### Version and updates

- **Version display**: the About page shows this fork's release name (e.g. `2.2.2-pre3-L3.1`), matching the GitHub release tag; iOS system versions use a numeric form (`CFBundleShortVersionString` / `CFBundleVersion`, e.g. `2.2.2.3.1`).
- **Update check**: checks this fork's GitHub Releases first and offers a link to the release page when a newer version exists; otherwise checks whether upstream is newer than the last synced upstream commit time (`UPSTREAM_BASE_TIME`) and only notes that a sync is pending.
- **iOS build scripts**: `build_ios.sh`, `restore_build.sh` and `sync_upstream.sh`; the minimum iOS version is raised to **iOS 15.0** (see [Build (iOS)](#build-ios) and [Syncing with upstream](#syncing-with-upstream)).

> **Tested scope**: the changes above target iOS and were verified on an iPhone 13 Pro Max (iOS 27.0.1); Android, Windows, Linux and macOS are untested and may behave differently from upstream.

## Features (from upstream)

Apart from the changes above, all features come from the upstream project; for the full list and documentation, refer to the [upstream README](https://github.com/bggRGjQaUbCoE/PiliPlus/blob/main/README.md).

- Recommendations, weekly/hot videos, popular live streams, anime list; search (hot words, history, default keyword, duration filter), feeds, live sections, interactive videos, articles
- Playback: gesture controls (double-tap seek/play-pause, swipe for brightness/volume, long-press 2× speed), quality/audio-codec selection, danmaku and subtitles, high-energy progress bar, super resolution, Live Photo, resume playback, picture-in-picture
- Community and account: threaded comments, dislikes, notes, emoji and rich text, direct messages, multi-account with account purposes, reporting, triple-action animations
- Favourites and Watch Later management, offline caching, watch history, WebDAV backup and restore, SponsorBlock, AI dubbing, SuperChat
- Desktop extras: DLNA casting, Geetest/SMS login, video-to-GIF clipping, and more

## Download

[Releases](https://github.com/chiyansama/Piliplus-Liquid-Glass/releases) provides **unsigned iOS IPA** builds (e.g. `PiliPlus_ios_2.2.2-pre3-L3.1.ipa`) compiled from this fork's source, for sideloading with tools such as SideStore. Each IPA is published together with its corresponding source commit under GPLv3 (see [License and compliance](#license-and-compliance)).

Release versions follow `<upstream official version>-L<major>.<minor>`, where `L` stands for Liquid Glass. Regular small updates only bump the minor number (e.g. `L1.2` → `L1.3`), while a substantial release bumps the major number (e.g. `L1.3` → `L2.0`). For example, `2.2.2-pre3-L3.1` is a Liquid Glass release of this fork based on upstream `2.2.2-pre3`; the IPA is named `PiliPlus_ios_<version>.ipa`. Because iOS only accepts dot-separated numeric version strings, the in-app version (`CFBundleShortVersionString` and `CFBundleVersion`) uses the corresponding numeric form: `2.2.2-pre3-L3.1` corresponds to `2.2.2.3.1`.

The Releases page keeps **the current and the previous version** (removing the oldest one whenever a new version is published) to make downgrading easier; older builds can be obtained from upstream Releases or by building locally.

To build and sign the app yourself, follow the instructions below. For official upstream builds, see [upstream Releases](https://github.com/bggRGjQaUbCoE/PiliPlus/releases).

## Build (iOS)

### Requirements

- macOS with Xcode 26 or later (the native iOS 26 Liquid Glass tab bar needs the newer SDK; older Xcode still builds, but iOS 26 will not get the native tab bar)
- CocoaPods, PowerShell (`pwsh`), Go (to build the built-in mihomo core), Git and network access
- Flutter does **not** need to be installed: the script fetches version 3.50.4 as pinned in `.fvmrc`

### One command

```bash
bash build_ios.sh
```

The script performs the following steps:

1. `restore_build.sh` restores tracked files changed by the previous build;
2. prepares `../flutter-piliplus` next to the repository (Flutter 3.50.4, shallow-cloned on first run);
3. `pwsh lib/scripts/build.ps1` updates the version in `pubspec.yaml` and generates `pili_release.json`;
4. `pwsh lib/scripts/patch.ps1 iOS` fetches dependencies and patches the Flutter SDK and Pub dependencies, including this fork's `liquid_glass.patch`;
5. `python3 tool/apple_icons.py` replaces Material icons with Cupertino icons at build time;
6. `bash third_party/pili_clash/build.sh` builds the mihomo core `PiliClashCore.xcframework`;
7. `flutter build ios --release --no-codesign --dart-define-from-file=pili_release.json --no-pub`;
8. opens `ios/Runner.xcworkspace`.

Then pick your Team in Xcode, set a Bundle ID that is unique to you, and run on a device or use `Product → Archive`.
To sideload with tools such as SideStore, put `build/ios/iphoneos/Runner.app` into a `Payload/` folder and zip it as an unsigned IPA (run `codesign --force --sign -` on the embedded frameworks first).

### Notes

- The build **modifies** the `../flutter-piliplus` SDK in place; do not point it at your everyday Flutter installation;
- The first build needs network access for Flutter, Dart packages and Go modules; on slow networks, configure proxies for Git, your shell and Go modules;
- If the build fails while resolving Swift packages, run `flutter config --no-enable-swift-package-manager` and retry (this project uses CocoaPods);
- Running on the **simulator** from Xcode requires switching Run back to Debug (Flutter does not support Release on simulators); physical devices and archives can use Release;
- Other platforms (Android/Windows/Linux/macOS) build the same way as upstream; see the upstream README. This fork has not verified them.

## Syncing with upstream

When `origin` points to `bggRGjQaUbCoE/PiliPlus`, run:

```bash
bash sync_upstream.sh
```

The script restores the temporary files changed by the build, rebases local commits onto the latest `origin/main`, and updates `UPSTREAM_BASE_TIME` to the upstream commit time. If upstream conflicts with local changes, the rebase is aborted and the working tree is restored; resolve it manually.

## AI-assisted development notice

AI coding assistants were used while developing this fork's code, scripts and documentation, mainly **Claude** (Anthropic):

- They were used for the Liquid Glass UI adjustments, Apple-style colours and controls, the region-unlock proxy, the iOS build/sync scripts, this README (written and reorganised with AI assistance), and later AI-assisted dependency stability fixes and documentation updates;
- Every change was reviewed by a human, built locally, and verified on a device/simulator before being committed; the author is responsible for all content in this repository;
- Commits in Git history whose author is an AI assistant (e.g. `Claude <noreply@anthropic.com>`) are such changes; the real author is recorded for transparency;
- AI-assisted code comes with no warranty of quality or security — evaluate it yourself before use.

## License and compliance

- This project, including all changes in this fork, is released under the **GNU GPL v3.0**; the full text is in [LICENSE](LICENSE). As required by GPLv3 section 5, the modifications are listed in [Changes in this fork](#changes-in-this-fork) and kept in the Git history.
- When distributing binaries (for example a self-built IPA/APK), you must also provide or point to the complete corresponding source under GPLv3 (the matching commit or tag of this repository) together with the full `LICENSE` text.
- No restrictions beyond GPLv3 may be added (such as “non-commercial use only”, “no redistribution”, or “personal use only”). Commercial use and redistribution are permitted under the license, subject to applicable law.
- Third-party components: the Flutter SDK and the files modified by its patches are under BSD-3-Clause; shaders in `assets/shaders` are under MIT (see the LICENSE file in each directory), copyright of their respective authors; `shaders/liquid_glass.frag` was added by this fork and is released under GPLv3 with this repository; `third_party/piliplus_share` is a local copy of the upstream dependency `piliplus_share`, copyright of its original authors; `third_party/pili_clash` wraps the [mihomo](https://github.com/Metacubex/mihomo) core (GPL-3.0), copyright of its authors.
- Names and trademarks: the PiliPlus name and logo come from the upstream project; the bilibili name, marks and content belong to their respective owners. This fork is a third-party client, is not affiliated with bilibili, and provides no cracking of paid or membership content.
- The modifications in this fork are provided “AS IS”, without warranty of any kind, express or implied.

## Disclaimer

- This software is for study and technical exchange only; please delete it within 24 hours of downloading or building it. All APIs are collected from official websites; this project provides no cracked content. (This wording follows the original author's statement and is not an additional restriction on the GPL-3.0 license.)
- This software is not affiliated with bilibili. The author is not liable for any direct or indirect loss arising from the use of, or inability to use, this software.
- Please comply with the laws of your jurisdiction and bilibili's Terms of Service; do not use this software for commercial infringement.

## Issues

- For issues caused by **this fork's changes** (Liquid Glass UI, region unlock, iOS build scripts, etc.): open an issue in this repository and include your device model, iOS version, Xcode version, Flutter version and logs;
- For issues shared with upstream: please report them to the [upstream repository](https://github.com/bggRGjQaUbCoE/PiliPlus/issues) first; this fork does not guarantee handling them;
- Do not report this fork's issues to upstream, and please do not request unrelated feature customisations here.

## Acknowledgements

- Upstream project: [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- Upstream credits: original author [guozhigq/pilipala](https://github.com/guozhigq/pilipala), upstream author [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- Built-in proxy: [Metacubex/mihomo](https://github.com/Metacubex/mihomo)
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
