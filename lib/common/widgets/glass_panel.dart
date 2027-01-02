import 'package:PiliPlus/common/widgets/native_glass_tab_bar.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/rendering.dart' show PlatformViewHitTestBehavior;
import 'package:flutter/services.dart' show StandardMessageCodec;
import 'package:material_ui/material_ui.dart';
// 由 lib/scripts/material/liquid_glass_widget.patch 添加
// ignore: implementation_imports
import 'package:material_ui/src/liquid_glass.dart';

/// 是否使用 iOS 风格的玻璃和居中悬浮窗
bool get useIosGlass => defaultTargetPlatform == .iOS;

const Color kGlassBarrierColor = Color(0x26000000);

/// 视频页里的悬浮面板底板，非 iOS 保持原来的不透明样式
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.color,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(26)),
    this.plainRadius = const BorderRadius.all(Radius.circular(12)),
    this.alpha,
  });

  final Color color;
  final BorderRadius borderRadius;

  /// 非 iOS 时的圆角
  final BorderRadius plainRadius;

  /// 底色不透明度，默认按深浅自动选择
  final double? alpha;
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
    final shape = RoundedSuperellipseBorder(borderRadius: borderRadius);
    return ClipPath(
      clipper: ShapeBorderClipper(shape: shape),
      child: LiquidGlass(
        topRadius: borderRadius.topLeft.x,
        bottomRadius: borderRadius.bottomLeft.x,
        surface: color,
        child: Material(
          clipBehavior: Clip.antiAlias,
          color: color.withValues(alpha: alpha ?? glassAlpha(color)),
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
    return _PressScale(
      child: SizedBox(
        height: height,
        // 不加阴影：顶栏高度有限，阴影会被下方内容切出一条断层
        child: ClipPath(
          clipper: const ShapeBorderClipper(shape: StadiumBorder()),
          child: LiquidGlass(
            blur: 3,
            topRadius: height / 2,
            bottomRadius: height / 2,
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
    return _PressScale(
      scale: 0.92,
      child: GestureDetector(
      behavior: .opaque,
      onTap: onTap,
      child: SizedBox.square(
        dimension: 44,
        // 不裁剪，让无痕图标可以压在底板边上
        child: Stack(
          clipBehavior: .none,
          alignment: .center,
          children: [
            Positioned.fill(
              child: ClipOval(
                child: LiquidGlass(
                  blur: 3,
                  topRadius: 22,
                  bottomRadius: 22,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: CircleBorder(side: hairline),
                      color: scheme.surface.withValues(alpha: 0.3),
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
      ),
    );
  }
}

/// 竖向玻璃胶囊（iPhone Duo 式侧边栏的底板）
class GlassVerticalCapsule extends StatelessWidget {
  const GlassVerticalCapsule({super.key, required this.child});

  static const double width = 56;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.of(context);
    // iOS 26 起用系统的通透玻璃（和底栏同一种材质），折射和高光都由系统绘制
    if (NativeGlassTabBar.isSupported) {
      final dark = scheme.brightness == Brightness.dark;
      return SizedBox(
        width: width,
        child: Stack(
          children: [
            Positioned.fill(
              child: UiKitView(
                // 深浅色变化时重建原生视图
                key: ValueKey(dark),
                viewType: 'piliplus/glass_capsule',
                hitTestBehavior: PlatformViewHitTestBehavior.transparent,
                creationParams: {'dark': dark},
                creationParamsCodec: const StandardMessageCodec(),
              ),
            ),
            Material(type: MaterialType.transparency, child: child),
          ],
        ),
      );
    }
    final shape = StadiumBorder(
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
    );
    return SizedBox(
      width: width,
      child: ClipPath(
        clipper: const ShapeBorderClipper(shape: StadiumBorder()),
        child: LiquidGlass(
          blur: 2,
          topRadius: width / 2,
          bottomRadius: width / 2,
          child: Material(
            color: scheme.surface.withValues(alpha: 0.12),
            shape: shape,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// 胶囊里的竖向标签页：只显示图标，选中底块上下滑动
class GlassVerticalTabs extends StatelessWidget {
  const GlassVerticalTabs({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.items,
  });

  static const double _extent = 52;

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<({String label, Widget icon, Widget selectedIcon})> items;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return GlassVerticalCapsule(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: SizedBox(
          height: _extent * items.length,
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                top: _extent * selectedIndex,
                left: 0,
                right: 0,
                height: _extent,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const StadiumBorder(),
                    color: scheme.onSurface.withValues(alpha: 0.09),
                  ),
                ),
              ),
              Column(
                children: [
                  for (final (index, item) in items.indexed)
                    Semantics(
                      button: true,
                      selected: index == selectedIndex,
                      label: item.label,
                      child: _PressScale(
                        scale: 0.9,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onSelected(index),
                          child: SizedBox(
                            height: _extent,
                            width: double.infinity,
                            child: Center(
                              child: IconTheme.merge(
                                data: IconThemeData(
                                  size: 25,
                                  color: index == selectedIndex
                                      ? scheme.primary
                                      : scheme.onSurfaceVariant,
                                ),
                                child: index == selectedIndex
                                    ? item.selectedIcon
                                    : item.icon,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 按下立即缩小、松手回弹。只监听指针，不参与手势竞争；
/// 系统打开「减弱动态效果」时不缩放
class _PressScale extends StatefulWidget {
  const _PressScale({required this.child, this.scale = 0.97});

  final Widget child;
  final double scale;

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed && !reduceMotion ? widget.scale : 1,
        duration: Duration(milliseconds: _pressed ? 90 : 220),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
