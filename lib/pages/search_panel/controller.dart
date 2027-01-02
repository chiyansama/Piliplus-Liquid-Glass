import 'dart:async' show StreamSubscription, Timer;
import 'dart:math' show max;

import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/search.dart';
import 'package:PiliPlus/models/common/search/article_search_type.dart';
import 'package:PiliPlus/models/common/search/search_type.dart';
import 'package:PiliPlus/models/common/search/user_search_type.dart';
import 'package:PiliPlus/models/common/search/video_search_type.dart';
import 'package:PiliPlus/models/search/result.dart';
import 'package:PiliPlus/pages/common/common_list_controller.dart';
import 'package:PiliPlus/pages/search_result/controller.dart';
import 'package:PiliPlus/services/clash_service.dart';
import 'package:PiliPlus/utils/extension/scroll_controller_ext.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';

class SearchPanelController<R extends SearchNumData<T>, T>
    extends CommonListController<R, T> {
  SearchPanelController({
    required this.keyword,
    required this.searchType,
    required this.tag,
  });
  final String tag;
  final String keyword;
  final SearchType searchType;
  SearchType get searchType_ => searchType;

  // sort
  // common
  String order = '';

  // video
  VideoDurationType? videoDurationType; // int duration
  VideoZoneType? videoZoneType; // int? tids;
  int? pubBegin;
  int? pubEnd;

  // user
  Rx<UserOrderType>? userOrderType;
  Rx<UserType>? userType;

  // article
  Rx<ArticleZoneType>? articleZoneType; // int? categoryId;

  SearchResultController? searchResultController;

  void onSortSearch({
    bool getBack = true,
    String? label,
  }) {
    if (getBack) Get.back();
    SmartDialog.dismiss();
    if (label != null) {
      SmartDialog.showToast("「$label」的筛选结果");
    }
    SmartDialog.showLoading(msg: 'loading');
    onReload().whenComplete(SmartDialog.dismiss);
  }

  StreamSubscription? _listener;

  void cancelListener() {
    _listener?.cancel();
  }

  @override
  void onInit() {
    super.onInit();
    try {
      searchResultController = Get.find<SearchResultController>(tag: tag);
      _listener = searchResultController!.toTopIndex.listen((index) {
        if (index == searchType.index) {
          scrollController.animToTop();
        }
      });
    } catch (_) {}
    queryData();
  }

  @override
  List<T>? getDataList(R response) {
    return response.list;
  }

  @override
  bool customHandleResponse(bool isRefresh, Success<R> response) {
    if (isRefresh) {
      searchResultController?.count[searchType.index] =
          response.response.numResults ?? 0;
    }
    return false;
  }

  String? gaiaVtoken;

  Timer? _timer;
  void _stopTimer() {
    if (_timer != null) {
      _timer!.cancel();
      _timer = null;
    }
  }

  @override
  Future<LoadingState<R>> customGetData() =>
      ClashService.enabled &&
          (searchType_ == .media_bangumi || searchType_ == .media_ft)
      ? _searchAllRegions()
      : _search();

  final _seenSeasons = <int>{};

  /// 直连结果之外，再合并香港、台湾节点搜到的番剧
  Future<LoadingState<R>> _searchAllRegions() async {
    // 直连和代理同时发；代理慢的话不让整个搜索一直干等
    final directFuture = _search();
    final extra = await ClashService.inRegions(_search).timeout(
      const Duration(seconds: 8),
      onTimeout: () => [],
    );
    final direct = await directFuture;
    if (extra.isEmpty) return direct;
    if (page == 1) _seenSeasons.clear();
    final all = <SearchPgcData>[
      if (direct case Success(:final response)) response as SearchPgcData,
      for (final response in extra) response as SearchPgcData,
    ];
    var total = 0;
    final list = <SearchPgcItemModel>[];
    for (final data in all) {
      total = max(total, data.numResults ?? 0);
      for (final item in data.list ?? const <SearchPgcItemModel>[]) {
        final id = item.seasonId;
        if (id == null || _seenSeasons.add(id)) list.add(item);
      }
    }
    return Success(SearchPgcData(numResults: total, list: list) as R);
  }

  Future<LoadingState<R>> _search() => SearchHttp.searchByType<R>(
    searchType: searchType_,
    keyword: keyword,
    page: page,
    order: order,
    duration: videoDurationType?.index,
    tids: videoZoneType?.tids,
    orderSort: userOrderType?.value.orderSort,
    userType: userType?.value.index,
    categoryId: articleZoneType?.value.categoryId,
    pubBegin: pubBegin,
    pubEnd: pubEnd,
    gaiaVtoken: gaiaVtoken,
    onSuccess: _onSuccess,
  );

  void _onSuccess(String gaiaVtoken) {
    this.gaiaVtoken = gaiaVtoken;
    SmartDialog.showLoading(onDismiss: _stopTimer);
    _timer = Timer(const Duration(milliseconds: 500), _onRequery);
  }

  void _onRequery() {
    _stopTimer();
    SmartDialog.dismiss(status: .loading);
    if (!isClosed) queryData(page == 1);
  }

  @override
  Future<void> onReload() {
    scrollController.jumpToTop();
    return super.onReload();
  }

  @override
  void onClose() {
    _stopTimer();
    super.onClose();
  }
}
