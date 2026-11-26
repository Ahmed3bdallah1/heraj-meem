import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Inline video for the ad carousel: tap to play / pause.
class AdVideoPlayer extends StatefulWidget {
  const AdVideoPlayer({super.key, required this.url, this.height = 350});

  final String url;
  final double height;

  @override
  State<AdVideoPlayer> createState() => _AdVideoPlayerState();
}

class _AdVideoPlayerState extends State<AdVideoPlayer> {
  late final VideoPlayerController _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..setLooping(true)
      ..initialize().then((_) {
        if (mounted) setState(() {});
      }).catchError((_) {
        if (mounted) setState(() => _failed = true);
      });
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _controller.value.isInitialized;
    return Container(
      color: Colors.black,
      width: double.infinity,
      height: widget.height,
      child: _failed
          ? const Center(
              child: Icon(Icons.videocam_off, color: Colors.white54, size: 40),
            )
          : !ready
              ? const Center(child: CircularProgressIndicator())
              : GestureDetector(
                  onTap: () => _controller.value.isPlaying
                      ? _controller.pause()
                      : _controller.play(),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AspectRatio(
                        aspectRatio: _controller.value.aspectRatio,
                        child: VideoPlayer(_controller),
                      ),
                      if (!_controller.value.isPlaying)
                        const Icon(
                          Icons.play_circle_fill,
                          color: Colors.white70,
                          size: 64,
                        ),
                    ],
                  ),
                ),
    );
  }
}
