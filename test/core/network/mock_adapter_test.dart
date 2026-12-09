import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/core/network/debug_flags.dart';
import 'package:notice101/core/network/dio_client.dart';
import 'package:notice101/core/network/mock_adapter.dart';

/// The mock API follows the contract in CLAUDE.md §4.
void main() {
  late Dio dio;

  setUp(() {
    final adapter = MockNoticesAdapter(
      flags: DebugFlags(),
      latency: Duration.zero,
      loadJson: () => File('assets/mock/notices.json').readAsString(),
      isOnline: () async => true,
    );
    dio = createDioClient(adapter);
  });

  Future<List<dynamic>> getNotices({String? filter}) async {
    final response = await dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: filter == null ? null : {'filter': filter},
    );
    expect(response.data!['server_time'], isA<String>());
    return response.data!['notices'] as List<dynamic>;
  }

  test('the default latency is 5 seconds', () {
    expect(kMockLatency, const Duration(seconds: 5));
  });

  test('GET /notices returns all 12, ?filter=unread only unread', () async {
    expect(await getNotices(), hasLength(12));

    final unread = await getNotices(filter: 'unread');
    expect(unread, hasLength(5));
    expect(unread.every((n) => n['is_read'] == false), isTrue);
  });

  test('POST /notices/{id}/read is reflected by the next GET', () async {
    final response = await dio.post<Map<String, dynamic>>('/notices/n01/read');

    expect(response.data, {'id': 'n01', 'is_read': true});
    expect(await getNotices(filter: 'unread'), hasLength(4));
  });

  test('POST /notices/{id}/unread flips it back', () async {
    await dio.post<void>('/notices/n03/unread');

    expect(await getNotices(filter: 'unread'), hasLength(6));
  });

  test('POST /notices/read-all reports how many changed', () async {
    final response = await dio.post<Map<String, dynamic>>('/notices/read-all');

    expect(response.data, {'updated': 5});
    expect(await getNotices(filter: 'unread'), isEmpty);
  });

  test('unknown notice or path answers 404', () async {
    Future<int?> statusOf(Future<Object?> request) async {
      try {
        await request;
        return 200;
      } on DioException catch (e) {
        return e.response?.statusCode;
      }
    }

    expect(await statusOf(dio.post<void>('/notices/nope/read')), 404);
    expect(await statusOf(dio.get<void>('/somewhere')), 404);
  });
}
