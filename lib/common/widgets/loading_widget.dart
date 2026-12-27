import 'package:PiliPlus/common/widgets/glass_panel.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({
    super.key,
    this.msg = 'loading...',
    required this.progress,
  });

  ///loading msg
  final String msg;
  final RxDouble progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurfaceVariant = theme.colorScheme.onSurfaceVariant;
    return GlassPanel(
      color: theme.dialogTheme.backgroundColor ?? theme.colorScheme.surface,
      borderRadius: const BorderRadius.all(Radius.circular(15)),
      plainRadius: const BorderRadius.all(Radius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        child: Column(
        spacing: 20,
        mainAxisSize: MainAxisSize.min,
        children: [
          //loading animation
          SizedBox.square(
            dimension: 40,
            child: Obx(
              () => CircularProgressIndicator(
                color: onSurfaceVariant,
                strokeWidth: 3,
                value: progress.value,
              ),
            ),
          ),
          //msg
          Text(msg, style: TextStyle(color: onSurfaceVariant)),
        ],
      ),
      ),
    );
  }
}
