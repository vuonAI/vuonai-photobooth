import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/photobooth_api.dart';
import 'screens/capture_screen.dart';
import 'screens/mode_picker.dart';
import 'screens/newspaper_editor.dart';
import 'screens/result_screen.dart';

enum BoothScreen { modes, capture, newspaperEditor, result }

class BoothHome extends StatefulWidget {
  const BoothHome({super.key, required this.cameras, required this.isAndroid});
  final List<CameraDescription> cameras;
  final bool isAndroid;

  @override
  State<BoothHome> createState() => _BoothHomeState();
}

class _BoothHomeState extends State<BoothHome> {
  PhotoboothApi? api;
  BoothConfig? config;
  List<Map<String, dynamic>> newspapers = [];
  CameraController? camera;
  BoothAction? selectedAction;
  BoothScreen screen = BoothScreen.modes;
  String mode = 'newspaper';
  String? mediaId;
  String status = '';
  String error = '';
  String theme = '';
  String filter = 'original';
  String backendUrl = '';
  String pluginUrl = '';
  int newspaperIndex = 0;
  bool busy = false;
  bool loading = true;
  final nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSavedSettings();
  }

  Future<void> _loadSavedSettings() async {
    final preferences = await SharedPreferences.getInstance();
    final defaultHost = widget.isAndroid ? 'http://10.0.2.2' : 'http://127.0.0.1';
    backendUrl = preferences.getString('backendUrl') ?? '$defaultHost:8002';
    pluginUrl = preferences.getString('pluginUrl') ?? '$defaultHost:8001';
    api = PhotoboothApi(baseUrl: backendUrl, pluginUrl: pluginUrl);
    await _refresh();
  }

  Future<void> _refresh() async {
    final client = api;
    if (client == null) return;
    setState(() { loading = true; error = ''; });
    try {
      final values = await Future.wait([client.loadConfig(), client.loadNewspapers()]);
      if (!mounted) return;
      setState(() { config = values[0] as BoothConfig; newspapers = values[1] as List<Map<String, dynamic>>; loading = false; });
    } catch (exception) {
      if (!mounted) return;
      setState(() { error = 'Chưa nối được backend: $exception'; loading = false; });
    }
  }

  Future<void> _openSettings() async {
    final backend = TextEditingController(text: backendUrl);
    final plugin = TextEditingController(text: pluginUrl);
    final saved = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('Kết nối photobooth'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: backend, decoration: const InputDecoration(labelText: 'Backend URL', hintText: 'http://192.168.1.20:8002')),
        const SizedBox(height: 12),
        TextField(controller: plugin, decoration: const InputDecoration(labelText: 'Plugin Báo xưa URL', hintText: 'http://192.168.1.20:8001')),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Lưu'))],
    ));
    if (saved != true) return;
    final preferences = await SharedPreferences.getInstance();
    backendUrl = backend.text.trim();
    pluginUrl = plugin.text.trim();
    await preferences.setString('backendUrl', backendUrl);
    await preferences.setString('pluginUrl', pluginUrl);
    api?.close();
    api = PhotoboothApi(baseUrl: backendUrl, pluginUrl: pluginUrl);
    await _refresh();
  }

  Future<void> _openCamera({required String nextMode, required BoothAction action}) async {
    mode = nextMode;
    selectedAction = action;
    mediaId = null;
    status = '';
    error = '';
    try {
      if (widget.cameras.isNotEmpty) {
        await camera?.dispose();
        camera = CameraController(widget.cameras.first, ResolutionPreset.high, enableAudio: false);
        await camera!.initialize();
      }
      if (mounted) setState(() => screen = BoothScreen.capture);
    } catch (exception) {
      if (!mounted) return;
      setState(() { error = 'Không mở được camera: $exception'; screen = BoothScreen.capture; });
    }
  }

  Future<void> _capture() async {
    final action = selectedAction;
    final client = api;
    if (action == null || client == null || busy) return;
    setState(() { busy = true; status = 'Đang chụp theo cấu hình máy…'; error = ''; });
    try {
      final result = await client.capture(action);
      if (!mounted) return;
      setState(() { mediaId = result.id; screen = mode == 'newspaper' ? BoothScreen.newspaperEditor : BoothScreen.result; status = ''; });
    } catch (exception) {
      if (mounted) setState(() { error = '$exception'; status = ''; });
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _finishNewspaper() async {
    final client = api;
    final id = mediaId;
    if (client == null || id == null || newspapers.isEmpty) return;
    setState(() { busy = true; error = ''; status = 'Đang dựng trang báo…'; });
    try {
      client.setGuest(nameController.text.trim(), theme);
      await client.finalizeNewspaper(id: id, slug: newspapers[newspaperIndex]['slug'].toString(), filter: filter);
      if (mounted) setState(() { screen = BoothScreen.result; status = ''; });
    } catch (exception) {
      if (mounted) setState(() { error = '$exception'; status = ''; });
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _print() async {
    final client = api;
    final id = mediaId;
    final actionId = config?.printActionId;
    if (client == null || id == null || actionId == null) return;
    setState(() { busy = true; error = ''; });
    try {
      await client.printMedia(id: id, actionId: actionId);
      if (mounted) setState(() => status = 'Đã gửi lệnh in');
    } catch (exception) {
      if (mounted) setState(() => error = '$exception');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _reset() async {
    await camera?.dispose();
    camera = null;
    nameController.clear();
    if (mounted) setState(() { screen = BoothScreen.modes; mediaId = null; status = ''; error = ''; theme = ''; filter = 'original'; });
  }

  void _selectAction(BoothAction action) => _openCamera(nextMode: action.group, action: action);

  @override
  void dispose() {
    camera?.dispose();
    nameController.dispose();
    api?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nhật Báo Kỷ Niệm', style: TextStyle(fontFamily: 'AlfaSlabOne', color: Color(0xffe2ae48))), actions: [IconButton(tooltip: 'Cấu hình kết nối', onPressed: _openSettings, icon: const Icon(Icons.settings_outlined, size: 28))]),
    body: SafeArea(child: loading ? const Center(child: CircularProgressIndicator()) : Column(children: [
      if (error.isNotEmpty) Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: _message(error, isError: true)),
      if (status.isNotEmpty) Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: _message(status)),
      Expanded(child: _screenBody()),
    ])),
  );

  Widget _screenBody() {
    final client = api;
    if (screen == BoothScreen.modes) {
      final current = config;
      if (current == null || client == null) return Center(child: FilledButton.icon(onPressed: _openSettings, icon: const Icon(Icons.link), label: const Text('Cấu hình backend')));
      final newspaperAvailable = (current.actions['image'] ?? []).any((action) => action.id == 'ChupBao1');
      return ModePicker(config: current, backendUrl: backendUrl, onNewspaper: newspaperAvailable ? _startNewspaper : () => setState(() => error = 'Backend chưa có action ChupBao1'), onMode: _selectAction);
    }
    final id = mediaId;
    if (screen == BoothScreen.capture) {
      final current = newspapers.isNotEmpty && mode == 'newspaper' ? newspapers[newspaperIndex] : null;
      return CaptureScreen(mode: mode, actionName: selectedAction?.name ?? '', camera: camera, newspaperAsset: current == null ? null : 'assets/mau/nho/${current['slug']}.png', newspaperName: current?['ten']?.toString() ?? '', newspaperIndex: newspaperIndex, newspaperCount: newspapers.length, busy: busy, onPrevious: () => setState(() => newspaperIndex = (newspaperIndex + newspapers.length - 1) % newspapers.length), onNext: () => setState(() => newspaperIndex = (newspaperIndex + 1) % newspapers.length), onCapture: _capture, onBack: _reset);
    }
    if (id == null || client == null) return const SizedBox.shrink();
    final mediaUrl = client.mediaUri(id).toString();
    if (screen == BoothScreen.newspaperEditor) return NewspaperEditor(imageUrl: mediaUrl, nameController: nameController, theme: theme, filter: filter, busy: busy, onTheme: (value) => setState(() => theme = value), onFilter: (value) => setState(() => filter = value), onFinish: _finishNewspaper, onRetake: _startNewspaper);
    return ResultScreen(mediaUrl: mediaUrl, isVideo: mode == 'video', busy: busy, canPrint: config?.printActionId != null && mode != 'video', onPrint: _print, onNewPhoto: _reset);
  }

  void _startNewspaper() => _openCamera(nextMode: 'newspaper', action: const BoothAction(id: 'ChupBao1', name: 'Báo xưa', group: 'image'));

  Widget _message(String text, {bool isError = false}) => Container(width: double.infinity, padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: isError ? const Color(0xff48231f) : const Color(0xff211d18), borderRadius: BorderRadius.circular(12)), child: Text(text, style: TextStyle(color: isError ? const Color(0xffffc9c2) : null, fontSize: 16)));
}
