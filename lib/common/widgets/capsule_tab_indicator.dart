import 'dart:math' show min;

import 'package:material_ui/material_ui.dart';

/// iOS 样式的标签指示器：选中项背后的胶囊底色
class CapsuleTabIndicator extends Decoration {
  const CapsuleTabIndicator({required this.color});

  final Color color;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _CapsulePainter(color);
}

class _CapsulePainter extends BoxPainter {
  _CapsulePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final area = offset & configuration.size!;
    final rect = Rect.fromCenter(
      center: area.center,
      width: area.width - 4,
      height: min(30.0, area.height - 6),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)),
      Paint()..color = color,
    );
  }
}
