import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

// A static (non-autoplaying) video thumbnail for cards: initializes just far
// enough to show the first frame, then stays paused and muted — so video
// listings get a real preview instead of CachedNetworkImage trying (and
// failing) to load a video file as a still image.
class VideoThumbnail extends StatefulWidget {
  final String url;
  final double playIconSize;
  const VideoThumbnail({Key? key, required this.url, this.playIconSize = 26})
      : super(key: key);

  @override
  State<VideoThumbnail> createState() => _VideoThumbnailState();
}

class _VideoThumbnailState extends State<VideoThumbnail> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    try {
      await controller.initialize();
      await controller.setVolume(0);
      // Some Android players leave the surface black until a frame is
      // decoded; seeking forces the first frame to render.
      await controller.seekTo(const Duration(milliseconds: 1));
      if (!mounted) {
        controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } catch (_) {
      controller.dispose();
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final ready = controller != null && controller.value.isInitialized;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2B2B2B), Color(0xFF111111)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (ready)
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: controller.value.size.width,
                height: controller.value.size.height,
                child: VideoPlayer(controller),
              ),
            )
          else if (_failed)
            const Center(
              child: Icon(Icons.videocam_off_outlined, color: Colors.white54),
            )
          else
            const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white70),
              ),
            ),
          if (ready)
            Center(
              child: Container(
                padding: EdgeInsets.all(widget.playIconSize * 0.4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.white.withValues(alpha: 0.6), width: 1.5),
                ),
                child: Icon(Icons.play_arrow_rounded,
                    color: Colors.white, size: widget.playIconSize),
              ),
            ),
        ],
      ),
    );
  }
}
