import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// 手机端的 HTTP 文件服务器。
///
/// 路由：
///   GET  /                     网页（电脑浏览器打开）
///   GET  /api/files           发送区文件列表（电脑端下载）
///   GET  /download/<name>    下载发送区文件（支持 Range 续传）
///   POST /api/upload/start    开始上传 {name,size} -> {uploadId,received}
///   POST /api/upload/chunk    分块上传（?uploadId=&start=，raw body）
///   POST /api/upload/complete 完成上传（?uploadId=），落盘到发送区
class FileServer {
  late Directory sendDir;
  late Directory receivedDir;
  final String Function() webPageProvider;

  HttpServer? _server;
  int _port = 0;
  String _localIp = '';
  final Map<String, _UploadSession> _uploads = {};

  FileServer({required this.webPageProvider});

  bool get isRunning => _server != null;

  String get address => _localIp.isEmpty ? '' : 'http://$_localIp:$_port';

  Future<void> start() async {
    if (_server != null) return;
    _server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    _port = _server!.port;
    _localIp = await _detectLocalIp();
    _server!.listen(_handleRequest);
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
  }

  Future<String> _detectLocalIp() async {
    try {
      final interfaces = await NetworkInterface.list();
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            return addr.address;
          }
        }
      }
    } catch (_) {}
    return '127.0.0.1';
  }

  Future<void> _handleRequest(HttpRequest request) async {
    try {
      final path = request.uri.path;
      final method = request.method;

      if (method == 'GET' && path == '/') {
        await _serveWeb(request);
        return;
      }
      if (method == 'GET' && path == '/api/files') {
        await _serveFileList(request);
        return;
      }
      if (method == 'GET' && path.startsWith('/download/')) {
        await _serveDownload(request, path.substring('/download/'.length));
        return;
      }
      if (method == 'POST' && path == '/api/upload/start') {
        await _uploadStart(request);
        return;
      }
      if (method == 'POST' && path == '/api/upload/chunk') {
        await _uploadChunk(request);
        return;
      }
      if (method == 'POST' && path == '/api/upload/complete') {
        await _uploadComplete(request);
        return;
      }
      _json(request, 404, {'error': 'not found'});
    } catch (e) {
      try {
        _json(request, 500, {'error': '$e'});
      } catch (_) {}
    }
  }

  void _json(HttpRequest request, int status, Map<String, dynamic> body) {
    request.response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(body));
    request.response.close();
  }

  Future<void> _serveWeb(HttpRequest request) async {
    final html = webPageProvider();
    request.response
      ..statusCode = 200
      ..headers.contentType = ContentType.html
      ..write(html);
    await request.response.close();
  }

  Future<void> _serveFileList(HttpRequest request) async {
    final List<Map<String, dynamic>> files = [];
    if (sendDir.existsSync()) {
      final entities = sendDir.listSync();
      for (final e in entities) {
        if (e is File) {
          final stat = e.statSync();
          if (stat.size >= 0) {
            files.add({
              'name': p.basename(e.path),
              'size': stat.size,
              'mtime': stat.modified.millisecondsSinceEpoch,
            });
          }
        }
      }
      files.sort((a, b) => (b['mtime'] as int).compareTo(a['mtime'] as int));
    }
    _json(request, 200, {'files': files});
  }

  Future<void> _serveDownload(HttpRequest request, String encodedName) async {
    final name = Uri.decodeComponent(encodedName);
    final file = File(p.join(sendDir.path, name));
    if (!file.existsSync()) {
      _json(request, 404, {'error': 'file not found'});
      return;
    }
    final stat = await file.stat();
    final total = stat.size;
    final range = request.headers.value('range');

    if (range != null && range.startsWith('bytes=')) {
      final parts = range.substring('bytes='.length).split('-');
      final start = int.tryParse(parts[0]) ?? 0;
      int end = parts.length > 1 && parts[1].isNotEmpty
          ? int.parse(parts[1])
          : total - 1;
      end = end.clamp(start, total - 1);
      final length = end - start + 1;
      request.response
        ..statusCode = 206
        ..headers.contentType = _contentTypeFor(name)
        ..headers.contentLength = length
        ..headers.add(
          HttpHeaders.contentRangeHeader,
          'bytes $start-$end/$total',
        )
        ..headers.add(HttpHeaders.acceptRangesHeader, 'bytes');
      await file.openRead(start, length).pipe(request.response);
    } else {
      request.response
        ..statusCode = 200
        ..headers.contentType = _contentTypeFor(name)
        ..headers.contentLength = total
        ..headers.add(HttpHeaders.acceptRangesHeader, 'bytes');
      await file.openRead().pipe(request.response);
    }
  }

  ContentType _contentTypeFor(String name) {
    final ext = p.extension(name).toLowerCase();
    switch (ext) {
      case '.html':
      case '.htm':
        return ContentType.html;
      case '.json':
        return ContentType.json;
      case '.png':
        return ContentType('image', 'png');
      case '.jpg':
      case '.jpeg':
        return ContentType('image', 'jpeg');
      case '.gif':
        return ContentType('image', 'gif');
      case '.svg':
        return ContentType('image', 'svg+xml');
      case '.mp4':
        return ContentType('video', 'mp4');
      case '.pdf':
        return ContentType('application', 'pdf');
      case '.zip':
        return ContentType('application', 'zip');
      default:
        return ContentType.binary;
    }
  }

  // ---- 上传（分块 + 续传） ----

  Future<void> _uploadStart(HttpRequest request) async {
    final body = await _readJson(request);
    final name = (body['name'] as String?)?.trim() ?? '';
    final size = int.tryParse('${body['size']}') ?? 0;
    if (name.isEmpty) {
      _json(request, 400, {'error': 'name required'});
      return;
    }
    final safeName = _safeName(name);
    final uploadId = '${DateTime.now().microsecondsSinceEpoch}'
        '${_randomSuffix()}';
    final partFile = File(p.join(receivedDir.path, '.parts', '$uploadId.part'));
    if (!partFile.parent.existsSync()) {
      partFile.parent.createSync(recursive: true);
    }
    final received = partFile.existsSync() ? partFile.statSync().size : 0;
    _uploads[uploadId] = _UploadSession(
      uploadId: uploadId,
      name: safeName,
      size: size,
      partFile: partFile,
    );
    _json(request, 200, {
      'uploadId': uploadId,
      'received': received,
      'size': size,
    });
  }

  Future<void> _uploadChunk(HttpRequest request) async {
    final uploadId = request.uri.queryParameters['uploadId'];
    final session = uploadId == null ? null : _uploads[uploadId];
    if (session == null) {
      _json(request, 400, {'error': 'invalid uploadId'});
      return;
    }
    final bytes = await request.fold<List<int>>(
      <int>[],
      (prev, chunk) => prev..addAll(chunk),
    );
    final sink = session.partFile.openSync(mode: FileMode.writeOnlyAppend);
    sink.writeFromSync(bytes, 0);
    sink.closeSync();
    _json(request, 200, {'ok': true, 'written': bytes.length});
  }

  Future<void> _uploadComplete(HttpRequest request) async {
    final uploadId = request.uri.queryParameters['uploadId'];
    final session = uploadId == null ? null : _uploads[uploadId];
    if (session == null) {
      _json(request, 400, {'error': 'invalid uploadId'});
      return;
    }
    final finalFile = File(p.join(receivedDir.path, session.name));
    await session.partFile.rename(finalFile.path);
    _uploads.remove(uploadId);
    _json(request, 200, {'ok': true, 'name': session.name});
  }

  Future<Map<String, dynamic>> _readJson(HttpRequest request) async {
    final raw = utf8.decode(
      await request.fold<List<int>>(<int>[], (p, c) => p..addAll(c)),
    );
    if (raw.isEmpty) return {};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  String _safeName(String name) {
    final base = p.basename(name).replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    return base.isEmpty ? 'file' : base;
  }

  String _randomSuffix() {
    final r = DateTime.now().microsecondsSinceEpoch % 100000;
    return r.toRadixString(16).padLeft(5, '0');
  }
}

class _UploadSession {
  final String uploadId;
  final String name;
  final int size;
  final File partFile;
  _UploadSession({
    required this.uploadId,
    required this.name,
    required this.size,
    required this.partFile,
  });
}
