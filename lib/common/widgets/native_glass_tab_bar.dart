import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

typedef GlassTabItem = ({String label, String icon, String? badge});

/// 系统 UITabBar，iOS 26 起自带液态玻璃（需用 Xcode 26 及以上编译）
class NativeGlassTabBar extends StatefulWidget {
  const NativeGlassTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<GlassTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static final bool isSupported = () {
    if (!Platform.isIOS) return false;
    final match = RegExp(r'\d+').firstMatch(Platform.operatingSystemVersion);
    return match != null && int.parse(match[0]!) >= 26;
  }();

  @override
  State<NativeGlassTabBar> createState() => _NativeGlassTabBarState();
}

class _NativeGlassTabBarState extends State<NativeGlassTabBar> {
  static const _viewType = 'piliplus/glass_tab_bar';
  MethodChannel? _channel;

  Map<String, Object?> get _state {
    final colorScheme = Theme.of(context).colorScheme;
    return {
      'items': [
        for (final e in widget.items)
          {'label': e.label, 'icon': e.icon, 'badge': e.badge},
      ],
      'selected': widget.selectedIndex,
      'dark': colorScheme.brightness == Brightness.dark,
      'tint': colorScheme.primary.toARGB32(),
    };
  }

  void _sync() => _channel?.invokeMethod('update', _state);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(NativeGlassTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _onCreated(int id) {
    _channel = MethodChannel('$_viewType/$id')
      ..setMethodCallHandler((call) async {
        if (call.method == 'select' && mounted) {
          widget.onSelected(call.arguments as int);
          // 点击当前页时原生与 Flutter 状态一致，这里统一校准一次
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _sync();
          });
        }
      });
    _sync();
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 49 + MediaQuery.viewPaddingOf(context).bottom,
      child: UiKitView(
        viewType: _viewType,
        creationParams: _state,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _onCreated,
        gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
          Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
        },
      ),
    );
  }
}
