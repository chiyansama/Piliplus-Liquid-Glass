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
        clipBehavior: .antiAlias,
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
