import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'video_controls_overlay.dart';

class VideoPlayerBox extends StatefulWidget {
  const VideoPlayerBox({super.key, required this.url, this.autoplay = false});

  final String url;
  final bool autoplay;

  @override
  State<VideoPlayerBox> createState() => _VideoPlayerBoxState();
}

class _VideoPlayerBoxState extends State<VideoPlayerBox> {
  VideoPlayerController? _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _setup();
  }

  @override
  void didUpdateWidget(covariant VideoPlayerBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _disposeController();
      _setup();
    }
  }

  Future<void> _setup() async {
    if (widget.url.isEmpty) return;
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller = controller;
    await controller.initialize();
    if (!mounted) return;
    setState(() {
      _initialized = true;
    });
    if (widget.autoplay) {
      controller.play();
    }
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  void _disposeController() {
    _controller?.dispose();
    _controller = null;
    _initialized = false;
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized || _controller == null) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    final controller = _controller!;
    return AspectRatio(
      aspectRatio: controller.value.aspectRatio == 0 ? 16 / 9 : controller.value.aspectRatio,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          VideoPlayer(controller),
          VideoControlsOverlay(
            controller: controller,
            onFullscreen: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) {
                return _FullscreenPlayer(url: widget.url, position: controller.value.position);
              }));
            },
          ),
        ],
      ),
    );
  }
}

class _FullscreenPlayer extends StatefulWidget {
  const _FullscreenPlayer({required this.url, required this.position});

  final String url;
  final Duration position;

  @override
  State<_FullscreenPlayer> createState() => _FullscreenPlayerState();
}

class _FullscreenPlayerState extends State<_FullscreenPlayer> {
  late final VideoPlayerController _controller =
      VideoPlayerController.networkUrl(Uri.parse(widget.url));

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _controller.initialize();
    await _controller.seekTo(widget.position);
    await _controller.play();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black),
      body: Center(
        child: _controller.value.isInitialized
            ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    VideoPlayer(_controller),
                    VideoControlsOverlay(controller: _controller),
                  ],
                ),
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}

