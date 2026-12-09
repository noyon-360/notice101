import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import 'debug_flags.dart';

/// How long every mock request takes. Long on purpose so the loading
/// skeleton is easy to see; change this one constant to speed it up.
const kMockLatency = Duration(seconds: 5);

const _mockAsset = 'assets/mock/notices.json';

/// A fake server that plugs into Dio. It answers:
///   GET  /notices                 → {server_time, notices}
///   GET  /notices?filter=unread   → same shape, only unread
///   POST /notices/{id}/read       → {id, is_read: true}
///   POST /notices/{id}/unread     → {id, is_read: false}
///   POST /notices/read-all        → {updated: count}
/// Read flags live in memory here, so the next GET reflects them.
class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required this.flags,
    this.latency = kMockLatency,
    Future<String> Function()? loadJson,
    Future<bool> Function()? isOnline,
  }) : _loadJson = loadJson ?? (() => rootBundle.loadString(_mockAsset)),
       _isOnline = isOnline ?? _hasInternet;

  final DebugFlags flags;
  final Duration latency;
  final Future<String> Function() _loadJson;
  final Future<bool> Function() _isOnline;

  /// The in-memory "database", filled from the JSON asset on first use.
  List<Map<String, dynamic>>? _notices;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await Future<void>.delayed(latency);

    // Behave like a real server when the phone is offline.
    if (!await _isOnline()) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No internet connection',
      );
    }

    final notices = _notices ??= await _readAsset();
    final path = options.uri.path;
    final isGet = options.method == 'GET';

    if (isGet && path == '/notices') {
      if (flags.takeLoadFailure()) return _json(503, {'error': 'mock'});
      final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
      return _json(200, {
        'server_time': DateTime.now().toUtc().toIso8601String(),
        'notices': [
          for (final n in notices)
            if (!unreadOnly || n['is_read'] != true) n,
        ],
      });
    }

    if (isGet) return _json(404, {'error': 'not found'});
    if (flags.takeSaveFailure()) return _json(503, {'error': 'mock'});

    if (path == '/notices/read-all') {
      final unread = notices.where((n) => n['is_read'] != true).toList();
      for (final n in unread) {
        n['is_read'] = true;
      }
      return _json(200, {'updated': unread.length});
    }

    final match = RegExp(r'^/notices/([^/]+)/(read|unread)$').firstMatch(path);
    final notice = match == null
        ? null
        : notices.where((n) => n['id'] == match.group(1)).firstOrNull;
    if (notice == null) return _json(404, {'error': 'not found'});

    notice['is_read'] = match!.group(2) == 'read';
    return _json(200, {'id': notice['id'], 'is_read': notice['is_read']});
  }

  @override
  void close({bool force = false}) {}

  Future<List<Map<String, dynamic>>> _readAsset() async {
    final data = jsonDecode(await _loadJson()) as Map<String, dynamic>;
    return [
      for (final n in data['notices'] as List) Map<String, dynamic>.from(n),
    ];
  }

  ResponseBody _json(int status, Object body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  /// A cheap real connectivity check, so turning on airplane mode shows the
  /// error state and Retry works again after reconnecting.
  static Future<bool> _hasInternet() async {
    try {
      final result = await InternetAddress.lookup('example.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty;
    } on Object {
      return false;
    }
  }
}
