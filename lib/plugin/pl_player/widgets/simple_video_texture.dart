import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:media_kit_video/media_kit_video.dart';

// ignore: camel_case_types
typedef simpleVideo = SimpleVideo;

class SimpleVideo extends StatefulWidget {
  final VideoController controller;
  final double? aspectRatio;
  final FilterQuality filterQuality;

  const SimpleVideo({
    super.key,
    required this.controller,
    this.aspectRatio,
    this.filterQuality = FilterQuality.low,
  });

  @override
  State<SimpleVideo> createState() => SimpleVideoState();
}

class SimpleVideoState extends State<SimpleVideo> {
  late double _devicePixelRatio;
  late bool _visible =
      widget.controller.player.state.width > 0 &&
      widget.controller.player.state.height > 0;

  late final StreamSubscription<(int, int)> _subscription;
  late final StreamSubscription<Duration> _positionSubscription;

  @override
  void initState() {
    super.initState();
    // --------------------------------------------------
    // Do not show the video frame until width & height are available.
    // Since [ValueNotifier<Rect?>] inside [VideoController] only gets updated by the render loop (i.e. it will not fire when video's width & height are not available etc.), it's important to handle this separately here.
    _subscription = widget.controller.player.stream.size.listen((value) {
      _setVisible(value.$1 > 0 && value.$2 > 0);
    });
    // 有声音但黑屏：打开新视频时尺寸先被清零，若新旧参数相同，mpv 可能
    // 不再发送尺寸事件，画面就一直不显示。播放进度在走时直接向 mpv 查询
    _positionSubscription = widget.controller.player.stream.position.listen(
      (position) {
        final player = widget.controller.player;
        if (_visible || position == Duration.zero || player.disposed) return;
        final width = int.tryParse(
          player.getProperty('video-out-params/dw'),
        );
        if (width != null && width > 0) {
          _setVisible(true);
        }
      },
    );
  }

  void _setVisible(bool visible) {
    if (_visible != visible) {
      _visible = visible;
      // ignore: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member
      widget.controller.rect.notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    _positionSubscription.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final ctr = widget.controller;
    return ListenableBuilder(
      listenable: Listenable.merge([ctr.id, ctr.rect]),
      builder: (context, _) {
        final id = ctr.id.value;
        final rect = ctr.rect.value;
        if (id != null && rect != null && _visible) {
          return SizedBox(
            width: widget.aspectRatio == null
                ? rect.width / _devicePixelRatio
                : rect.height / _devicePixelRatio * widget.aspectRatio!,
            height: rect.height / _devicePixelRatio,
            child: Texture(textureId: id, filterQuality: widget.filterQuality),
          );
        }
        return const SizedBox();
      },
    );
  }
}
