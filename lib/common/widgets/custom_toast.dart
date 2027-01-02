import 'package:PiliPlus/common/widgets/glass_panel.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:material_ui/material_ui.dart';

class CustomToast extends StatelessWidget {
  const CustomToast(this.msg, {super.key});

  final String msg;

  static double toastOpacity = Pref.defaultToastOp;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    return ViewSafeArea.bottom(
      minBottom: 30,
      child: GlassPanel(
        color: useIosGlass
            ? colorScheme.surface
            : colorScheme.primaryContainer.withValues(alpha: toastOpacity),
        // iOS 上沿用“气泡透明度”设置，但不超过玻璃可读上限
        alpha: toastOpacity < 0.6 ? toastOpacity : 0.6,
        borderRadius: const .all(.circular(20)),
        plainRadius: const .all(.circular(20)),
        child: Padding(
          padding: const .symmetric(horizontal: 17, vertical: 10),
          child: Text(
            msg,
            style: TextStyle(
              fontSize: 13,
              color: useIosGlass
                  ? colorScheme.onSurface
                  : colorScheme.onPrimaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}

class LoadingWidget extends StatelessWidget {
  const LoadingWidget(this.msg, {super.key});

  ///loading msg
  final String msg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurfaceVariant = theme.colorScheme.onSurfaceVariant;
    return GlassPanel(
      color: theme.dialogTheme.backgroundColor ?? theme.colorScheme.surface,
      borderRadius: const BorderRadius.all(Radius.circular(15)),
      plainRadius: const BorderRadius.all(Radius.circular(15)),
      child: Padding(
        padding: const .symmetric(horizontal: 30, vertical: 20),
        child: Column(
        spacing: 20,
        mainAxisSize: .min,
        children: [
          //loading animation
          if (useIosGlass)
            CupertinoActivityIndicator(radius: 15, color: onSurfaceVariant)
          else
            CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation(onSurfaceVariant),
            ),
          //msg
          Text(msg, style: TextStyle(color: onSurfaceVariant)),
        ],
      ),
      ),
    );
  }
}

class NotifyWarning extends StatelessWidget {
  const NotifyWarning(this.msg, {super.key});

  final String msg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurfaceVariant = theme.colorScheme.onSurfaceVariant;
    return GlassPanel(
      color: theme.dialogTheme.backgroundColor ?? theme.colorScheme.surface,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      plainRadius: const BorderRadius.all(Radius.circular(8)),
      child: Padding(
        padding: const .symmetric(horizontal: 20, vertical: 10),
        child: Column(
        spacing: 5,
        mainAxisSize: .min,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 22,
            color: onSurfaceVariant,
          ),
          Text(msg, style: TextStyle(color: onSurfaceVariant)),
        ],
      ),
      ),
    );
  }
}
