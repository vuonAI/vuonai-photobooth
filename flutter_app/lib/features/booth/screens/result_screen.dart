import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.mediaUrl, required this.isVideo, required this.busy, required this.canPrint, required this.onPrint, required this.onNewPhoto});

  final String mediaUrl;
  final bool isVideo;
  final bool busy;
  final bool canPrint;
  final VoidCallback onPrint;
  final VoidCallback onNewPhoto;

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    Center(child: ConstrainedBox(constraints: const BoxConstraints(maxHeight: 620), child: isVideo ? _VideoResult(url: mediaUrl) : Image.network(mediaUrl, fit: BoxFit.contain, errorBuilder: (_, _, _) => const Icon(Icons.image_not_supported, size: 60)))),
    const SizedBox(height: 16),
    if (canPrint) FilledButton.icon(onPressed: busy ? null : onPrint, icon: const Icon(Icons.print), label: const Text('In ảnh')),
    const SizedBox(height: 8),
    OutlinedButton(onPressed: onNewPhoto, child: const Text('Chụp tấm mới')),
  ]);
}

class _VideoResult extends StatelessWidget {
  const _VideoResult({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) => AspectRatio(aspectRatio: 16 / 9, child: _VideoPlayerSurface(url: url));
}

class _VideoPlayerSurface extends StatefulWidget {
  const _VideoPlayerSurface({required this.url});
  final String url;

  @override
  State<_VideoPlayerSurface> createState() => _VideoPlayerSurfaceState();
}

class _VideoPlayerSurfaceState extends State<_VideoPlayerSurface> {
  // Kept in a separate stateful surface so video playback is disposed with this route.
  VideoPlayerController? controller;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    // The video player package is loaded by the app, keeping image-only flows lightweight.
    final player = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    if (!mounted) { player.dispose(); return; }
    setState(() => controller = player);
    await player.initialize();
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = controller;
    if (player == null || !player.value.isInitialized) return const Center(child: CircularProgressIndicator());
    return Stack(alignment: Alignment.center, children: [VideoPlayer(player), IconButton.filled(onPressed: () => setState(() => player.value.isPlaying ? player.pause() : player.play()), icon: Icon(player.value.isPlaying ? Icons.pause : Icons.play_arrow))]);
  }
}
