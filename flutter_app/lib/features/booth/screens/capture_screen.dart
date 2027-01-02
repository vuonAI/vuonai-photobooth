import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CaptureScreen extends StatelessWidget {
  const CaptureScreen({super.key, required this.mode, required this.actionName, required this.camera, required this.newspaperAsset, required this.newspaperName, required this.newspaperIndex, required this.newspaperCount, required this.busy, required this.onPrevious, required this.onNext, required this.onCapture, required this.onBack});

  final String mode;
  final String actionName;
  final CameraController? camera;
  final String? newspaperAsset;
  final String newspaperName;
  final int newspaperIndex;
  final int newspaperCount;
  final bool busy;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onCapture;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final preview = AspectRatio(aspectRatio: 1654 / 2339, child: ClipRRect(borderRadius: BorderRadius.circular(14), child: Stack(fit: StackFit.expand, children: [
      if (camera != null && camera!.value.isInitialized) CameraPreview(camera!) else const ColoredBox(color: Color(0xff211d18), child: Center(child: Icon(Icons.photo_camera_outlined, size: 64, color: Color(0xffe2ae48)))),
      if (newspaperAsset != null) Image.asset(newspaperAsset!, fit: BoxFit.fill),
      if (busy) const ColoredBox(color: Color(0x99000000), child: Center(child: CircularProgressIndicator())),
    ])));
    final controls = Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(mode == 'newspaper' ? 'Chọn trang báo' : actionName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      if (mode == 'newspaper') ...[
        const SizedBox(height: 12),
        Row(children: [IconButton.filledTonal(onPressed: onPrevious, icon: const Icon(Icons.chevron_left), iconSize: 28), Expanded(child: Center(child: Text(newspaperName, style: const TextStyle(fontSize: 19)))), IconButton.filledTonal(onPressed: onNext, icon: const Icon(Icons.chevron_right), iconSize: 28)]),
      ],
      const SizedBox(height: 14),
      FilledButton.icon(onPressed: busy ? null : onCapture, icon: const Icon(Icons.camera_alt), label: Text(busy ? 'Đang chụp…' : 'Chụp')),
      const SizedBox(height: 8),
      OutlinedButton(onPressed: busy ? null : onBack, child: const Text('Chọn chế độ khác')),
    ]);
    if (constraints.maxWidth > 760) return Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Flexible(flex: 5, child: ConstrainedBox(constraints: const BoxConstraints(maxHeight: 680), child: preview)), const SizedBox(width: 28), Flexible(flex: 4, child: SingleChildScrollView(padding: const EdgeInsets.all(12), child: controls))]));
    return ListView(padding: const EdgeInsets.all(16), children: [Center(child: SizedBox(height: constraints.maxHeight * .58, child: preview)), const SizedBox(height: 18), controls]);
  });
}
