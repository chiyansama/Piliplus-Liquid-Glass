import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/retry_interceptor.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';

/// 内置代理：只给地区受限的番剧接口用，其它请求照常直连。
/// 订阅内容存在 localCache 里，不会进「导出设置」。
abstract final class ClashService {
  static const _channel = MethodChannel('pili_clash');

  /// [Request.get] 在这个 zone 里会改用代理客户端
  static const zoneKey = #piliClashDio;

  static const _testUrl = 'https://api.bilibili.com/x/report/click/now';

  static final _regions = [
    RegExp(r'港|🇭🇰|hong ?kong|\bHK', caseSensitive: false),
    RegExp(r'台|臺|🇹🇼|taiwan|\bTW', caseSensitive: false),
    RegExp(r'澳门|澳門|🇲🇴|maca[uo]|\bMO\b', caseSensitive: false),
  ];

  static final _locked = RegExp('地区|地區|区域|不可观看|啥都木有|不存在|10403|area');

  static bool get isSupported => Platform.isIOS;

  static bool get enabled =>
      isSupported &&
      GStorage.localCache.get('clashEnabled', defaultValue: false) &&
      subscription.isNotEmpty;

  static set enabled(bool value) =>
      GStorage.localCache.put('clashEnabled', value);

  static String get url =>
      GStorage.localCache.get('clashUrl', defaultValue: '');

  static String get subscription =>
      GStorage.localCache.get('clashSub', defaultValue: '');

  static List<String>? _names;
  static String? _lastGood;
  static Map<String, int>? _delays;
  static Dio? _dio;

  /// 节点选择是全局的，代理请求必须排队
  static Future<void> _queue = Future.value();

  static Future<Map<String, dynamic>> _call(String method, String arg) async {
    final reply = await _channel.invokeMethod<String>(method, arg);
    final Map<String, dynamic> data = jsonDecode(reply!);
    if (data['error'] case final String error) {
      throw Exception(error);
    }
    return data;
  }

  static Future<List<String>> _load(String text) async {
    final data = await _call('load', text);
    return _names = List<String>.from(data['names']);
  }

  /// 下载并保存订阅，返回节点数
  static Future<int> importSubscription(String link) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.getUrl(Uri.parse(link));
      // 大多数机场按 UA 返回 Clash 格式
      request.headers.set(HttpHeaders.userAgentHeader, 'clash.meta');
      final response = await request.close().timeout(
        const Duration(seconds: 30),
      );
      if (response.statusCode != 200) {
        throw Exception('订阅下载失败：HTTP ${response.statusCode}');
      }
      final text = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 30));
      final names = await _load(text);
      await GStorage.localCache.put('clashUrl', link);
      await GStorage.localCache.put('clashSub', text);
      _lastGood = null;
      _delays = null;
      return names.length;
    } finally {
      client.close(force: true);
    }
  }

  /// 港澳台节点的延迟，只含能连通的
  static Future<Map<String, int>> testNodes() async {
    final names = _names ?? await _load(subscription);
    final targets = names
        .where((name) => _regions.any((region) => region.hasMatch(name)))
        .toList();
    if (targets.isEmpty) {
      throw Exception('订阅里没有港澳台节点（按节点名识别）');
    }
    final data = await _call(
      'test',
      jsonEncode({'url': _testUrl, 'timeout': 3000, 'names': targets}),
    );
    return _delays = Map<String, int>.from(data['delays']);
  }

  /// 按延迟排序，但让港、台、澳轮流出现：有些番只限其中一个地区
  static List<String> _ordered(Map<String, int> delays) {
    final sorted = delays.keys.toList()
      ..sort((a, b) => delays[a]!.compareTo(delays[b]!));
    final groups = [
      for (final region in _regions) sorted.where(region.hasMatch).toList(),
    ];
    final result = <String>{};
    for (var i = 0; i < sorted.length; i++) {
      for (final group in groups) {
        if (i < group.length) result.add(group[i]);
      }
    }
    return result.take(8).toList();
  }

  static Future<void> _use(String name) async {
    // 每次切换都重新确认端口：应用挂起后监听可能已经失效
    final data = await _call('select', name);
    final int port = data['port'];
    _dio?.close(force: true);
    final dio = Dio(Request.dio.options)
      ..transformer = Request.dio.transformer
      ..httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () => HttpClient()
          ..autoUncompress = false
          ..connectionTimeout = const Duration(seconds: 8)
          ..findProxy = ((_) => 'PROXY 127.0.0.1:$port'),
      );
    dio.interceptors
      ..clear()
      // 重试拦截器绑定的是直连客户端，不能带过来
      ..addAll(Request.dio.interceptors.where((i) => i is! RetryInterceptor));
    _dio = dio;
  }

  static Future<LoadingState<T>> _via<T>(
    String name,
    Future<LoadingState<T>> Function() request,
  ) async {
    final previous = _queue;
    final done = Completer<void>();
    _queue = done.future;
    await previous;
    try {
      await _use(name);
      return await runZoned(request, zoneValues: {zoneKey: _dio});
    } finally {
      done.complete();
    }
  }

  /// 分别用香港、台湾节点再请求一次，返回成功的结果（番剧搜索合并用）
  static Future<List<T>> inRegions<T>(
    Future<LoadingState<T>> Function() request,
  ) async {
    final results = <T>[];
    if (!enabled) return results;
    try {
      final delays = _delays ?? await testNodes();
      final sorted = delays.keys.toList()
        ..sort((a, b) => delays[a]!.compareTo(delays[b]!));
      for (final region in _regions.take(2)) {
        for (final name in sorted.where(region.hasMatch).take(2)) {
          if (await _via(name, request) case Success(:final response)) {
            results.add(response);
            break;
          }
        }
      }
      // 一个都没通，下次重新测速
      if (results.isEmpty) _delays = null;
    } catch (e) {
      SmartDialog.showToast('内置代理：$e');
    }
    return results;
  }

  /// 先直连；像是地区限制时，用实际请求挨个验证节点能不能解锁
  static Future<LoadingState<T>> unlock<T>(
    Future<LoadingState<T>> Function() request,
  ) async {
    final direct = await request();
    if (!enabled ||
        direct is! Error ||
        !_locked.hasMatch('${direct.code} ${direct.errMsg}')) {
      return direct;
    }
    try {
      if (_lastGood case final name?) {
        final result = await _via(name, request);
        if (result is Success<T>) return result;
      }
      SmartDialog.showToast('正在测试港澳台节点…');
      for (final name in _ordered(_delays ?? await testNodes())) {
        final result = await _via(name, request);
        if (result is Success<T>) {
          _lastGood = name;
          SmartDialog.showToast('已通过节点：$name');
          return result;
        }
      }
      // 下次重新测速
      _lastGood = null;
      _delays = null;
      SmartDialog.showToast('试过的节点都无法解锁');
    } catch (e) {
      SmartDialog.showToast('内置代理：$e');
    }
    return direct;
  }
}
