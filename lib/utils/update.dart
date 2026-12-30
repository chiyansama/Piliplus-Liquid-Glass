import 'package:PiliPlus/build_config.dart';
import 'package:PiliPlus/http/api.dart';
import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:material_ui/material_ui.dart';

abstract final class Update {
  // 检查更新：先看本分支有没有新版本，没有再看上游要不要同步
  static Future<void> checkUpdate([bool isAuto = true]) async {
    if (kDebugMode) return;
    SmartDialog.dismiss();

    final fork = await _latestRelease(Api.forkReleases);
    if (fork != null && _isNewerFork(fork)) {
      _showRelease(
        isAuto: isAuto,
        title: '🎉 发现新版本',
        data: fork,
        url: '${fork['html_url']}',
      );
      return;
    }

    final upstream = await _latestRelease(Api.latestApp);
    if (upstream != null && _isNotSynced(upstream)) {
      _showRelease(
        isAuto: isAuto,
        title: '上游发布了新版本',
        data: upstream,
        note: '请等待同步上游更新',
      );
      return;
    }

    if (!isAuto) {
      SmartDialog.showToast(
        fork == null && upstream == null
            ? '检查更新失败，GitHub接口未返回数据，请检查网络'
            : '已是最新版本',
      );
    }
  }

  static Future<Map?> _latestRelease(String api) async {
    try {
      final res = await Request().get(
        api,
        options: Options(
          headers: {'user-agent': BrowserUa.mob},
          extra: {'account': const NoAccount()},
        ),
      );
      if (res.data case [final Map data, ...]) {
        return data;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('failed to check update: $e');
    }
    return null;
  }

  static int _createdAt(Map data) =>
      (DateTime.tryParse('${data['created_at']}')?.millisecondsSinceEpoch ??
          0) ~/
      1000;

  /// 版本号形如 2.2.2-pre3-L2.2：先比本分支的 L 版本，再比上游版本
  static List<int>? _parseTag(String tag) {
    final match = RegExp(
      r'^v?(\d+)\.(\d+)\.(\d+)(?:-pre(\d*))?-L(\d+)\.(\d+)$',
    ).firstMatch(tag);
    if (match == null) return null;
    int group(int i) => int.parse(match[i]!);
    final pre = match[4];
    return [
      group(5),
      group(6),
      group(1),
      group(2),
      group(3),
      // 正式版排在预览版后面
      pre == null ? 999 : (int.tryParse(pre) ?? 1),
    ];
  }

  static bool _isNewerFork(Map data) {
    final latest = _parseTag('${data['tag_name']}');
    final current = _parseTag(BuildConfig.releaseTag);
    // 版本号格式认不出时退回按时间比较
    if (latest == null || current == null) {
      return _createdAt(data) > BuildConfig.buildTime;
    }
    for (var i = 0; i < latest.length; i++) {
      if (latest[i] != current[i]) return latest[i] > current[i];
    }
    return false;
  }

  // 和已同步到的上游提交比较，而不是编译时间：没同步就重新编译也要提醒
  static bool _isNotSynced(Map data) {
    final synced = BuildConfig.upstreamTime > 0
        ? BuildConfig.upstreamTime
        : BuildConfig.buildTime;
    return _createdAt(data) > synced;
  }

  static void _showRelease({
    required bool isAuto,
    required String title,
    required Map data,
    String? url,
    String? note,
  }) {
    SmartDialog.show(
      animationType: SmartAnimationType.centerFade_otherSlide,
      builder: (context) {
        final colorScheme = ColorScheme.of(context);
        final outline = TextStyle(color: colorScheme.outline);
        return AlertDialog(
          title: Text(title),
          content: SizedBox(
            height: 280,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${data['tag_name']}',
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(height: 8),
                        Text('${data['body'] ?? ''}'),
                      ],
                    ),
                  ),
                ),
                if (note != null) ...[
                  const SizedBox(height: 8),
                  Text(note, style: outline),
                ],
              ],
            ),
          ),
          actions: [
            if (isAuto)
              TextButton(
                onPressed: () {
                  SmartDialog.dismiss();
                  GStorage.setting.put(SettingBoxKey.autoUpdate, false);
                },
                child: Text('不再提醒', style: outline),
              ),
            TextButton(
              onPressed: SmartDialog.dismiss,
              child: Text(url == null ? '知道了' : '取消', style: outline),
            ),
            if (url != null)
              TextButton(
                onPressed: () {
                  SmartDialog.dismiss();
                  PageUtils.launchURL(url);
                },
                child: const Text('前往 GitHub'),
              ),
          ],
        );
      },
    );
  }
}
