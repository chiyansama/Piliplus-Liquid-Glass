import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:material_ui/material_ui.dart';

class M3ELoadingIndicator extends StatelessWidget {
  const M3ELoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    // iOS 用系统样式的菊花，不用 MD3 的变形图标
    if (Theme.of(context).platform == .iOS) {
      return const SizedBox.square(
        dimension: 60,
        child: Center(child: CupertinoActivityIndicator(radius: 14)),
      );
    }
    return LoadingIndicator(
      polygons: _indeterminatePolygons,
      color: ColorScheme.of(context).secondaryFixedDim,
      constraints: const BoxConstraints(minWidth: 60.0, minHeight: 60.0),
    );
  }
}

final List<RoundedPolygon> _indeterminatePolygons =
    List<RoundedPolygon>.unmodifiable(<RoundedPolygon>[
      MaterialShapes.cookie9Sided,
      MaterialShapes.pentagon,
      MaterialShapes.pill,
      MaterialShapes.sunny,
      MaterialShapes.cookie4Sided,
      MaterialShapes.oval,
      MaterialShapes.softBurst,
    ]);
