import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';

class BoothAction {
  const BoothAction({required this.id, required this.name, required this.group});
  final String id;
  final String name;
  final String group;
}

class BoothConfig {
  const BoothConfig({required this.actions, required this.printActionId});
  final Map<String, List<BoothAction>> actions;
  final String? printActionId;

  factory BoothConfig.fromJson(Map<String, dynamic> json) {
    final actionGroups = (json['actions'] as Map<String, dynamic>? ?? {});
    final actions = <String, List<BoothAction>>{};
    for (final group in ['image', 'collage', 'animation', 'multicamera', 'video']) {
      actions[group] = ((actionGroups[group] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map((item) => BoothAction(
                id: item['id']?.toString() ?? '',
                name: item['name']?.toString() ?? item['id']?.toString() ?? group,
                group: group,
              ))
          .where((item) => item.id.isNotEmpty && !(group == 'image' && item.id == 'ChupBao1'))
          .toList();
    }
    final share = json['share'] as Map<String, dynamic>? ?? {};
    final shareActions = (share['actions'] as List? ?? []).whereType<Map<String, dynamic>>();
    final printAction = shareActions.where((action) {
      final processing = action['processing'] as Map<String, dynamic>? ?? {};
      return processing['ask_user_for_parameter_input'] != true;
    }).firstOrNull;
    final printActionId = printAction == null ? null : printAction['id']?.toString();
    return BoothConfig(
      actions: actions,
      printActionId: share['sharing_enabled'] == true ? printActionId : null,
    );
  }
}

class CaptureResult {
  const CaptureResult({required this.id, required this.group});
  final String id;
  final String group;
}

class PhotoboothApi {
  PhotoboothApi({required this.baseUrl, required this.pluginUrl});
  String baseUrl;
  String pluginUrl;
  final http.Client _client = http.Client();
  String _guestName = '';
  String _guestTheme = '';

  Uri _uri(String base, String path, [Map<String, String>? query]) {
    final normalized = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    return Uri.parse('$normalized$path').replace(queryParameters: query);
  }

  Future<BoothConfig> loadConfig() async {
    final response = await _client.get(_uri(baseUrl, '/api/config')).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) throw Exception('Backend trả về ${response.statusCode}');
    return BoothConfig.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<List<Map<String, dynamic>>> loadNewspapers() async {
    final source = await rootBundle.loadString('assets/mau/danh-sach.json');
    return (jsonDecode(source) as List).cast<Map<String, dynamic>>();
  }

  Future<CaptureResult> capture(BoothAction action) async {
    final done = Completer<CaptureResult>();
    final request = http.Request('GET', _uri(baseUrl, '/api/sse'));
    final sse = await _client.send(request).timeout(const Duration(seconds: 8));
    var eventName = '';
    final dataLines = <String>[];
    var triggerSent = false;
    late final StreamSubscription<String> subscription;
    subscription = sse.stream.transform(utf8.decoder).transform(const LineSplitter()).listen((line) {
      if (line.startsWith('event:')) eventName = line.substring(6).trim();
      if (line.startsWith('data:')) dataLines.add(line.substring(5).trimLeft());
      if (line.isEmpty && eventName == 'ProcessStateinfo' && dataLines.isNotEmpty) {
        try {
          final data = jsonDecode(dataLines.join('\n')) as Map<String, dynamic>;
          final target = data['target']?.toString();
          final model = data['jobmodel'] as Map<String, dynamic>?;
          final id = model?['present_mediaitem_id']?.toString();
          if (id != null && id.isNotEmpty) _captureId = id;
          if (!done.isCompleted && target == 'finished' && _captureId != null) {
            done.complete(CaptureResult(id: _captureId!, group: action.group));
          } else if (!done.isCompleted && triggerSent && target == null) {
            done.completeError(Exception('Backend đã hủy lượt chụp'));
          }
        } catch (error) {
          if (!done.isCompleted) done.completeError(error);
        }
        eventName = '';
        dataLines.clear();
      }
    }, onError: (Object error) {
      if (!done.isCompleted) done.completeError(error);
    });

    try {
      _captureId = null;
      final trigger = await _client.get(_uri(baseUrl, '/api/actions/${action.id}')).timeout(const Duration(seconds: 8));
      if (trigger.statusCode < 200 || trigger.statusCode >= 300) {
        throw Exception(trigger.statusCode == 400 ? 'Máy đang bận, hãy đợi rồi thử lại' : 'Không gọi được action ${action.id} (${trigger.statusCode})');
      }
      triggerSent = true;
      return await done.future.timeout(const Duration(seconds: 90));
    } finally {
      await subscription.cancel();
    }
  }

  String? _captureId;

  Uri mediaUri(String id) => _uri(baseUrl, '/media/full/$id');

  Future<void> setNewspaperTitle({required String name, required String theme}) async {
    final response = await _client.post(
      _uri(pluginUrl, '/khach'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'ten': name, 'chu_de': theme}),
    );
    if (response.statusCode != 200) throw Exception('Plugin Báo xưa trả về ${response.statusCode}');
  }

  Future<void> finalizeNewspaper({required String id, required String slug, required String filter}) async {
    await setNewspaperTitle(name: _guestName, theme: _guestTheme);
    final filterName = filter == 'original' ? 'BaoXua.$slug' : 'BaoXua.$slug--$filter';
    final response = await _client.patch(_uri(baseUrl, '/api/filter/$id', {'filter': filterName}));
    if (response.statusCode < 200 || response.statusCode >= 300) throw Exception('Không dựng được trang báo (${response.statusCode})');
  }

  void setGuest(String name, String theme) {
    _guestName = name;
    _guestTheme = theme;
  }

  Future<void> printMedia({required String id, required String actionId}) async {
    final response = await _client.post(_uri(baseUrl, '/api/share/actions/$id/$actionId'));
    if (response.statusCode < 200 || response.statusCode >= 300) throw Exception('Gửi lệnh in thất bại (${response.statusCode})');
  }

  void close() => _client.close();
}
