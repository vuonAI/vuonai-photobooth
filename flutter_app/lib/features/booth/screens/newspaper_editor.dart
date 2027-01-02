import 'package:flutter/material.dart';

class NewspaperEditor extends StatelessWidget {
  const NewspaperEditor({super.key, required this.imageUrl, required this.nameController, required this.theme, required this.filter, required this.busy, required this.onTheme, required this.onFilter, required this.onFinish, required this.onRetake});

  final String imageUrl;
  final TextEditingController nameController;
  final String theme;
  final String filter;
  final bool busy;
  final ValueChanged<String> onTheme;
  final ValueChanged<String> onFilter;
  final VoidCallback onFinish;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    Center(child: ConstrainedBox(constraints: const BoxConstraints(maxHeight: 430), child: Image.network(imageUrl, fit: BoxFit.contain, errorBuilder: (_, _, _) => const Icon(Icons.image_not_supported, size: 60)))),
    const SizedBox(height: 16),
    TextField(controller: nameController, maxLength: 16, decoration: const InputDecoration(labelText: 'Tên lên báo', border: OutlineInputBorder())),
    const SizedBox(height: 8),
    DropdownButtonFormField<String>(initialValue: theme, decoration: const InputDecoration(labelText: 'Dòng tít', border: OutlineInputBorder()), items: const [DropdownMenuItem(value: '', child: Text('Không tít')), DropdownMenuItem(value: 'anh-hung', child: Text('Người hùng')), DropdownMenuItem(value: 'hai-huoc', child: Text('Hài hước')), DropdownMenuItem(value: 'noi-tieng', child: Text('Nổi tiếng'))], onChanged: (value) => onTheme(value ?? '')),
    const SizedBox(height: 8),
    DropdownButtonFormField<String>(initialValue: filter, decoration: const InputDecoration(labelText: 'Nước ảnh', border: OutlineInputBorder()), items: const [DropdownMenuItem(value: 'original', child: Text('Đen trắng')), DropdownMenuItem(value: 'nau', child: Text('Nâu xưa')), DropdownMenuItem(value: 'mau', child: Text('Màu phim')), DropdownMenuItem(value: 'dam', child: Text('Đậm nét'))], onChanged: (value) => onFilter(value ?? 'original')),
    const SizedBox(height: 16),
    FilledButton(onPressed: busy ? null : onFinish, child: Text(busy ? 'Đang dựng báo…' : 'Ra báo')),
    const SizedBox(height: 8),
    OutlinedButton(onPressed: busy ? null : onRetake, child: const Text('Chụp lại')),
  ]);
}
