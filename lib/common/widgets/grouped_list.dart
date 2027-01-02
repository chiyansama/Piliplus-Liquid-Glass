import 'package:PiliPlus/common/widgets/glass_panel.dart';
import 'package:material_ui/material_ui.dart';

/// iOS「设置」样式：灰底上的内缩圆角分组。非 iOS 全部原样返回。

Color? groupedBackground(BuildContext context) {
  if (!useIosGlass) return null;
  final scheme = ColorScheme.of(context);
  return scheme.brightness == .dark ? scheme.surface : scheme.surfaceContainer;
}

Color _cellColor(ColorScheme scheme) =>
    scheme.brightness == .dark ? scheme.surfaceContainer : scheme.surface;

/// 分组内的条目据此隐藏图标、显示右箭头
class GroupedScope extends InheritedWidget {
  const GroupedScope({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GroupedScope>() != null;

  @override
  bool updateShouldNotify(GroupedScope oldWidget) => false;
}

/// 分组里的一行。[first]/[last] 决定圆角，可直接用在懒加载列表里
class GroupedRow extends StatelessWidget {
  const GroupedRow({
    super.key,
    required this.child,
    this.first = false,
    this.last = false,
    this.indent = 16,
  });

  final Widget child;
  final bool first;
  final bool last;

  /// 分隔线左侧缩进
  final double indent;

  @override
  Widget build(BuildContext context) {
    if (!useIosGlass) return child;
    final theme = Theme.of(context);
    const radius = Radius.circular(22);
    return Padding(
      padding: const .symmetric(horizontal: 16),
      child: Material(
        color: _cellColor(theme.colorScheme),
        clipBehavior: first || last ? .antiAlias : .none,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.vertical(
            top: first ? radius : .zero,
            bottom: last ? radius : .zero,
          ),
        ),
        child: Theme(
          data: theme.copyWith(
            // 去掉安卓的水波纹，只保留按下变色
            splashFactory: NoSplash.splashFactory,
            textTheme: theme.textTheme.copyWith(
              titleMedium: theme.textTheme.titleMedium!.copyWith(
                fontSize: 16,
                fontWeight: .w400,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: .min,
            children: [
              child,
              if (!last)
                Divider(
                  height: 0.5,
                  thickness: 0.5,
                  indent: indent,
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.6,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class GroupedSection extends StatelessWidget {
  const GroupedSection({super.key, required this.children, this.indent = 16});

  final List<Widget> children;
  final double indent;

  @override
  Widget build(BuildContext context) {
    if (!useIosGlass) return Column(children: children);
    return Padding(
      padding: const .only(bottom: 22),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++)
            GroupedRow(
              first: i == 0,
              last: i == children.length - 1,
              indent: indent,
              child: children[i],
            ),
        ],
      ),
    );
  }
}

/// 彩色圆角方块图标
class SettingIcon extends StatelessWidget {
  const SettingIcon({super.key, required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 30,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: color,
          shape: const RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
        ),
        child: Icon(icon, size: 20, color: Colors.white),
      ),
    );
  }
}

/// iOS 大标题：展开时靠左大字，上滑后收成居中的小标题
class SliverLargeTitle extends StatelessWidget {
  const SliverLargeTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _LargeTitleDelegate(
        title: title,
        topPadding: MediaQuery.viewPaddingOf(context).top,
        canPop: Navigator.canPop(context),
        background:
            groupedBackground(context) ?? ColorScheme.of(context).surface,
        color: ColorScheme.of(context).onSurface,
      ),
    );
  }
}

class _LargeTitleDelegate extends SliverPersistentHeaderDelegate {
  const _LargeTitleDelegate({
    required this.title,
    required this.topPadding,
    required this.canPop,
    required this.background,
    required this.color,
  });

  static const _barHeight = 44.0;
  static const _largeHeight = 52.0;

  final String title;
  final double topPadding;
  final bool canPop;
  final Color background;
  final Color color;

  @override
  double get minExtent => topPadding + _barHeight;

  @override
  double get maxExtent => minExtent + _largeHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps, {double? childExtent}) {
    final collapsed = shrinkOffset > _largeHeight * 0.6;
    return ColoredBox(
      color: background,
      child: ClipRect(
        child: Stack(
          children: [
            // 大标题跟着内容往上走，被顶栏盖住
            Positioned(
              left: 20,
              right: 20,
              top: minExtent - shrinkOffset,
              height: _largeHeight,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 34,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: minExtent,
              child: ColoredBox(
                color: background,
                child: Padding(
                  padding: EdgeInsets.only(top: topPadding),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (canPop)
                        const Positioned(left: 4, child: BackButton()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 56),
                        child: AnimatedOpacity(
                          opacity: collapsed ? 1 : 0,
                          duration: const Duration(milliseconds: 180),
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_LargeTitleDelegate oldDelegate) =>
      title != oldDelegate.title ||
      topPadding != oldDelegate.topPadding ||
      canPop != oldDelegate.canPop ||
      background != oldDelegate.background ||
      color != oldDelegate.color;
}
