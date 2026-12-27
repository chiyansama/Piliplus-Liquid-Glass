import 'dart:ui' show ColorFilter, ImageFilter;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

/// 是否使用 iOS 风格的玻璃和居中悬浮窗
bool get useIosGlass => defaultTargetPlatform == .iOS;

/// 与 lib/scripts/material/liquid_glass.patch 里的数值保持一致
const double kGlassAlpha = 0.42;
const Color kGlassBarrierColor = Color(0x26000000);

/// 模糊 + 提高饱和度，接近系统 Dock 的观感
final ImageFilter _glassFilter = ImageFilter.compose(
  outer: const ColorFilter.matrix(<double>[
    1.4722, -0.4290, -0.0433, 0, 0, //
    -0.1278, 1.1710, -0.0433, 0, 0, //
    -0.1278, -0.4290, 1.5567, 0, 0, //
    0, 0, 0, 1, 0, //
  ]),
  inner: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
);

/// 视频页里的悬浮面板底板，非 iOS 保持原来的不透明样式
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.color,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(26)),
    this.plainRadius = const BorderRadius.all(Radius.circular(12)),
    this.alpha = kGlassAlpha,
  });

  final Color color;
  final BorderRadius borderRadius;

  /// 非 iOS 时的圆角
  final BorderRadius plainRadius;
  final double alpha;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!useIosGlass) {
      return Material(
        clipBehavior: Clip.hardEdge,
        color: color,
        borderRadius: plainRadius,
        child: child,
      );
    }
    final shape = RoundedSuperellipseBorder(
      borderRadius: borderRadius,
      side: const BorderSide(color: Color(0x59FFFFFF)),
    );
    return ClipPath(
      clipper: ShapeBorderClipper(shape: shape),
      child: BackdropFilter(
        filter: _glassFilter,
        child: Material(
          clipBehavior: Clip.antiAlias,
          color: color.withValues(alpha: alpha),
          shape: shape,
          child: child,
        ),
      ),
    );
  }
}

/// 操作菜单：iOS 上是居中的玻璃悬浮窗，其它平台仍从底部弹出
Future<void> showActionMenu(BuildContext context, WidgetBuilder builder) {
  if (useIosGlass) {
    return showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: const .symmetric(vertical: 8),
          child: builder(context),
        ),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    clipBehavior: Clip.hardEdge,
    constraints: const BoxConstraints(),
    builder: builder,
  );
}

/// 搜索框的胶囊底板，非 iOS 原样返回
class GlassSearchCapsule extends StatelessWidget {
  const GlassSearchCapsule({super.key, required this.child, this.height = 40});

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!useIosGlass) {
      return child;
    }
    final scheme = ColorScheme.of(context);
    final shape = StadiumBorder(
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
    );
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: const ShapeDecoration(
          shape: StadiumBorder(),
          shadows: [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 12,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: ClipPath(
          clipper: const ShapeBorderClipper(shape: StadiumBorder()),
          child: BackdropFilter(
            filter: _glassFilter,
            child: Material(
              color: scheme.onSurface.withValues(alpha: 0.05),
              shape: shape,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// 头像的圆形玻璃底板：外圈白色玻璃 + 内圈浅色描边，非 iOS 原样返回
class GlassAvatarPlate extends StatelessWidget {
  const GlassAvatarPlate({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (!useIosGlass) {
      return child;
    }
    final scheme = ColorScheme.of(context);
    final hairline = BorderSide(
      color: scheme.outlineVariant.withValues(alpha: 0.7),
    );
    return GestureDetector(
      behavior: .opaque,
      onTap: onTap,
      child: SizedBox.square(
        dimension: 44,
        // 不裁剪，让无痕图标可以压在底板边上
        child: Stack(
          clipBehavior: .none,
          alignment: .center,
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: CircleBorder(),
                  shadows: [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 14,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: ClipOval(
                child: BackdropFilter(
                  filter: _glassFilter,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: CircleBorder(side: hairline),
                      color: scheme.surface.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox.square(
              dimension: 37,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: CircleBorder(side: hairline),
                  color: scheme.primary.withValues(alpha: 0.08),
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}
