import 'package:PiliPlus/common/widgets/grouped_list.dart';
import 'package:PiliPlus/services/clash_service.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// 内置代理：导入订阅、开关、测速
class ClashSettingPage extends StatefulWidget {
  const ClashSettingPage({super.key});

  @override
  State<ClashSettingPage> createState() => _ClashSettingPageState();
}

class _ClashSettingPageState extends State<ClashSettingPage> {
  late final _controller = TextEditingController(text: ClashService.url);
  List<MapEntry<String, int>>? _delays;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      SmartDialog.showToast('$e');
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _import() => _run(() async {
    final count = await ClashService.importSubscription(
      _controller.text.trim(),
    );
    ClashService.enabled = true;
    SmartDialog.showToast('已导入 $count 个节点');
  });

  Future<void> _test() => _run(() async {
    final delays = await ClashService.testNodes();
    _delays = delays.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    if (delays.isEmpty) SmartDialog.showToast('没有能连通的港澳台节点');
  });

  @override
  Widget build(BuildContext context) {
    final background = groupedBackground(context);
    return Scaffold(
      backgroundColor: background,
      appBar: background == null ? AppBar(title: const Text('港澳台解锁')) : null,
      body: CustomScrollView(
        slivers: [
          if (background != null) const SliverLargeTitle(title: '港澳台解锁'),
          SliverPadding(
            padding: .only(
              bottom: MediaQuery.viewPaddingOf(context).bottom + 20,
            ),
            sliver: SliverList.list(
              children: [
          const SizedBox(height: 12),
          GroupedSection(
            children: [
              SwitchListTile(
                title: const Text('启用内置代理'),
                subtitle: const Text('番剧搜索和受限番剧会用到'),
                value: ClashService.enabled,
                onChanged: ClashService.subscription.isEmpty
                    ? null
                    : (value) => setState(() => ClashService.enabled = value),
              ),
              Padding(
                padding: const .symmetric(horizontal: 16, vertical: 4),
                child: TextField(
                  controller: _controller,
                  autocorrect: false,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    hintText: 'Clash 订阅链接',
                    border: InputBorder.none,
                  ),
                ),
              ),
              ListTile(
                enabled: !_busy,
                title: const Text('导入 / 更新订阅'),
                onTap: _import,
              ),
              ListTile(
                enabled: !_busy && ClashService.subscription.isNotEmpty,
                title: const Text('测试港澳台节点'),
                onTap: _test,
              ),
            ],
          ),
          if (_busy) const LinearProgressIndicator(),
          for (final entry in _delays ?? const <MapEntry<String, int>>[])
            ListTile(
              dense: true,
              title: Text(entry.key),
              trailing: Text('${entry.value} ms'),
            ),
          Padding(
            padding: const .all(16),
            child: Text(
              '订阅只保存在本机。使用代理观看地区限定内容可能违反 B 站规则，并有账号风控风险。',
              style: TextStyle(color: ColorScheme.of(context).outline),
            ),
          ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
