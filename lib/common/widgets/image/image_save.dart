import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/button/icon_button.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/selection_text.dart';
import 'package:PiliPlus/http/user.dart';
import 'package:PiliPlus/pages/common/publish/publish_route.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/rendering.dart' show RenderProxyBox, BoxHitTestResult;
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:material_ui/material_ui.dart';

part 'image_save_layout.dart';

const _iconSize = 20.0;

enum _ImageCoverType {
  portrait(Style.aspectRatio3x4),
  landscape(Style.aspectRatio16x9),
  ;

  final double aspectRatio;

  const _ImageCoverType(this.aspectRatio);
}

void showPgcCover({
  required String? title,
  required String? cover,
  dynamic aid,
  String? bvid,
}) => imageSaveDialog(
  title: title,
  cover: cover,
  aid: aid,
  bvid: bvid,
  type: .portrait,
);

void imageSaveDialog({
  required String? title,
  required String? cover,
  dynamic aid,
  String? bvid,
  // ignore: library_private_types_in_public_api
  _ImageCoverType type = .landscape,
}) {
  Get.key.currentState!.push(
    PublishRoute(
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) {
        final colorScheme = ColorScheme.of(context);
        return _ImageCover(
          type: type,
          radius: Style.imgRadius,
          color: defaultTargetPlatform == .iOS
              ? colorScheme.surface.withValues(alpha: 0.8)
              : colorScheme.surface,
          child: Column(
            mainAxisSize: .min,
            children: [
              AspectRatio(
                aspectRatio: type.aspectRatio,
                child: NetworkImgLayer.adaptive(
                  src: cover,
                  quality: 100,
                  borderRadius: const .vertical(top: Style.imgRadius),
                ),
              ),
              Padding(
                padding: const .fromLTRB(12, 10, 8, 10),
                child: Row(
                  children: [
                    if (title != null)
                      Expanded(
                        child: SelectionText(
                          title,
                          style: const TextStyle(fontSize: 14),
                        ),
                      )
                    else
                      const Spacer(),
                    if (aid != null || bvid != null)
                      iconButton(
                        iconSize: _iconSize,
                        tooltip: '稍后再看',
                        onPressed: () => {
                          Get.back(),
                          UserHttp.toViewLater(aid: aid, bvid: bvid),
                        },
                        icon: const Icon(Icons.watch_later_outlined),
                      ),
                    if (cover != null && cover.isNotEmpty) ...[
                      if (PlatformUtils.isMobile)
                        iconButton(
                          iconSize: _iconSize,
                          tooltip: '分享',
                          onPressed: () {
                            Get.back();
                            ImageUtils.onShareImg(cover);
                          },
                          icon: const Icon(Icons.share),
                        )
                      else
                        iconButton(
                          iconSize: 18,
                          tooltip: '复制链接',
                          onPressed: () {
                            Get.back();
                            Utils.copyText(cover);
                          },
                          icon: const Icon(Icons.copy),
                        ),
                      iconButton(
                        iconSize: _iconSize,
                        tooltip: '保存封面图',
                        onPressed: () async {
                          bool saveStatus = await ImageUtils.downloadImg([
                            cover,
                          ]);
                          if (saveStatus) {
                            Get.back();
                          }
                        },
                        icon: const Icon(Icons.download),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        if (defaultTargetPlatform != .iOS) {
          return ScaleTransition(scale: animation, child: child);
        }
        // 类似系统长按菜单：背景逐渐模糊，卡片轻微放大出现
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return AnimatedBuilder(
          animation: curved,
          builder: (context, child) => BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 18 * curved.value,
              sigmaY: 18 * curved.value,
            ),
            child: child,
          ),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.85, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}
