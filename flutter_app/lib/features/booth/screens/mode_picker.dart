import 'package:flutter/material.dart';

import '../../../core/api/photobooth_api.dart';

class ModePicker extends StatelessWidget {
  const ModePicker({super.key, required this.config, required this.backendUrl, required this.onNewspaper, required this.onMode});

  final BoothConfig config;
  final String backendUrl;
  final VoidCallback onNewspaper;
  final ValueChanged<BoothAction> onMode;

  static const categories = <(String, String, IconData, String)>[
    ('image', 'Ảnh đơn', Icons.photo_camera, 'Chụp một ảnh theo cấu hình máy'),
    ('collage', 'Ảnh ghép', Icons.dashboard_customize, 'Chụp nhiều ảnh theo bố cục'),
    ('animation', 'Ảnh động', Icons.gif_box, 'Chụp nhiều khung hình tĩnh'),
    ('multicamera', 'Wigglegram đa camera', Icons.view_in_ar, 'Ghép góc nhìn từ nhiều camera'),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final columns = constraints.maxWidth > 980 ? 3 : constraints.maxWidth > 600 ? 2 : 1;
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Chọn chế độ chụp', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      Text('Backend $backendUrl', style: TextStyle(color: Colors.white.withValues(alpha: .66), fontSize: 15)),
      const SizedBox(height: 18),
      GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: columns, childAspectRatio: columns == 1 ? 2.5 : 1.65, crossAxisSpacing: 12, mainAxisSpacing: 12, children: [
        _ModeTile(icon: Icons.newspaper, title: 'Báo xưa', description: 'Chụp ảnh và dựng trang báo kỷ niệm', onTap: onNewspaper),
        ...categories.map((category) {
          final actions = config.actions[category.$1] ?? const <BoothAction>[];
          return _ModeTile(icon: category.$3, title: category.$2, description: category.$4, enabled: actions.isNotEmpty, onTap: () => _select(context, category.$2, actions), child: actions.length == 1 ? Text(actions.single.name) : null);
        }),
      ]),
      if ((config.actions['video'] ?? []).isNotEmpty) ...[
        const SizedBox(height: 22),
        const Text('Quay video', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...config.actions['video']!.map((action) => Card(child: ListTile(minTileHeight: 64, leading: const Icon(Icons.videocam_outlined), title: Text(action.name, style: const TextStyle(fontSize: 18)), subtitle: const Text('Luồng quay video riêng'), onTap: () => onMode(action)))),
      ],
    ]);
  });

  void _select(BuildContext context, String title, List<BoothAction> actions) {
    if (actions.length == 1) { onMode(actions.single); return; }
    showModalBottomSheet<void>(context: context, showDragHandle: true, builder: (context) => SafeArea(child: ListView(shrinkWrap: true, children: [Padding(padding: const EdgeInsets.all(18), child: Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold))), ...actions.map((action) => ListTile(minTileHeight: 60, title: Text(action.name, style: const TextStyle(fontSize: 18)), trailing: const Icon(Icons.chevron_right), onTap: () { Navigator.pop(context); onMode(action); }))])));
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({required this.icon, required this.title, required this.description, required this.onTap, this.enabled = true, this.child});
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;
  final bool enabled;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Card(child: InkWell(borderRadius: BorderRadius.circular(16), onTap: enabled ? onTap : null, child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [Icon(icon, size: 42, color: const Color(0xffe2ae48)), const SizedBox(width: 16), Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)), const SizedBox(height: 5), Text(enabled ? description : 'Chưa cấu hình trên backend', style: const TextStyle(fontSize: 15)), ?child])), if (!enabled) const Icon(Icons.lock_outline)]))));
}
