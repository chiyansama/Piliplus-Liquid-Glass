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
    return Scaffold(
      appBar: AppBar(title: const Text('港澳台解锁')),
      body: ListView(
        padding: .only(bottom: MediaQuery.viewPaddingOf(context).bottom + 20),
        children: [
          SwitchListTile(
            title: const Text('启用内置代理'),
            subtitle: const Text('仅在番剧受地区限制时使用'),
            value: ClashService.enabled,
            onChanged: ClashService.subscription.isEmpty
                ? null
                : (value) => setState(() => ClashService.enabled = value),
          ),
          Padding(
            padding: const .fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _controller,
              autocorrect: false,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Clash 订阅链接',
                border: OutlineInputBorder(
                  borderRadius: .all(.circular(12)),
                ),
              ),
            ),
          ),
          ListTile(
            enabled: !_busy,
            leading: const Icon(Icons.download),
            title: const Text('导入 / 更新订阅'),
            onTap: _import,
          ),
          ListTile(
            enabled: !_busy && ClashService.subscription.isNotEmpty,
            leading: const Icon(Icons.speed),
            title: const Text('测试港澳台节点'),
            onTap: _test,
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
    );
  }
}
