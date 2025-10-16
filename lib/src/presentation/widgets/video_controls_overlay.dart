import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoControlsOverlay extends StatefulWidget {
  const VideoControlsOverlay({super.key, required this.controller, this.onFullscreen});

  final VideoPlayerController controller;
  final VoidCallback? onFullscreen;

  @override
  State<VideoControlsOverlay> createState() => _VideoControlsOverlayState();
}

class _VideoControlsOverlayState extends State<VideoControlsOverlay> {
  bool _visible = true;

  String _format(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = d.inHours;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _visible = !_visible),
      child: Stack(
        children: [
          if (_visible)
            Container(
              color: Colors.black26,
            ),
          if (_visible)
            Align(
              alignment: Alignment.center,
              child: IconButton(
                iconSize: 56,
                icon: Icon(
                  widget.controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    widget.controller.value.isPlaying
                        ? widget.controller.pause()
                        : widget.controller.play();
                  });
                },
              ),
            ),
          if (_visible)
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: Column(
                children: [
                  ValueListenableBuilder(
                    valueListenable: widget.controller,
                    builder: (context, VideoPlayerValue value, _) {
                      final position = value.position;
                      final duration = value.duration;
                      final totalMs = duration.inMilliseconds;
                      final posMs = position.inMilliseconds.clamp(0, totalMs);
                      return Row(
                        children: [
                          Text(_format(position), style: const TextStyle(color: Colors.white, fontSize: 12)),
                          Expanded(
                            child: Slider(
                              value: totalMs == 0 ? 0 : posMs / totalMs,
                              onChanged: (v) {
                                final seekTo = Duration(milliseconds: (v * totalMs).toInt());
                                widget.controller.seekTo(seekTo);
                              },
                              activeColor: Colors.white,
                              inactiveColor: Colors.white38,
                            ),
                          ),
                          Text(_format(duration),
                              style: const TextStyle(color: Colors.white, fontSize: 12)),
                          IconButton(
                            onPressed: widget.onFullscreen,
                            icon: const Icon(Icons.fullscreen, color: Colors.white),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

