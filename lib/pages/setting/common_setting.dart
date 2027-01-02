import 'package:PiliPlus/common/widgets/grouped_list.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:material_ui/material_ui.dart';

class CommonSetting extends StatefulWidget {
  const CommonSetting({
    super.key,
    required this.settingType,
    this.showAppBar = true,
  });

  final bool showAppBar;
  final SettingType settingType;

  @override
  State<CommonSetting> createState() => _CommonSettingState();
}

class _CommonSettingState extends State<CommonSetting> {
  late List<SettingsModel> settings;

  void _initSettings() {
    settings = widget.settingType.settings;
  }

  @override
  void initState() {
    super.initState();
    _initSettings();
  }

  @override
  void didUpdateWidget(CommonSetting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.settingType != oldWidget.settingType) {
      _initSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final showAppBar = widget.showAppBar;
    final background = groupedBackground(context);
    return SimpleScaffold(
      backgroundColor: background,
      // iOS 用大标题，放在滚动内容里
      appBar: showAppBar && background == null
          ? AppBar(
              title: Text(widget.settingType.title),
              backgroundColor: background,
              centerTitle: background == null ? null : true,
            )
          : null,
      body: CustomScrollView(
        key: ValueKey(widget.settingType),
        slivers: [
          if (showAppBar && background != null)
            SliverLargeTitle(title: widget.settingType.title),
          ViewSliverSafeArea.bottom(
            left: showAppBar,
            right: showAppBar,
            sliver: SliverPadding(
              padding: .only(top: background == null ? 0 : 12),
              sliver: SliverList.builder(
                itemCount: settings.length,
                itemBuilder: (context, index) {
                  final item = settings[index].widget;
                  if (background == null) return item;
                  return GroupedScope(
                    child: GroupedRow(
                      first: index == 0,
                      last: index == settings.length - 1,
                      child: item,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
