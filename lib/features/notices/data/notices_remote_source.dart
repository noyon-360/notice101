import 'package:dio/dio.dart';

import '../../../core/error/app_failure.dart';
import 'notice_dto.dart';

/// Talks HTTP (through Dio) and turns every error into an [AppFailure].
class NoticesRemoteSource {
  NoticesRemoteSource(this._dio);

  final Dio _dio;

  Future<NoticesResponseDto> getNotices({bool unreadOnly = false}) {
    return _guard(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/notices',
        queryParameters: unreadOnly ? {'filter': 'unread'} : null,
      );
      return NoticesResponseDto.fromJson(response.data!);
    });
  }

  Future<void> setRead(String id, {required bool isRead}) {
    final action = isRead ? 'read' : 'unread';
    return _guard(() => _dio.post<void>('/notices/$id/$action'));
  }

  Future<void> markAllRead() {
    return _guard(() => _dio.post<void>('/notices/read-all'));
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw _toFailure(e);
    } on Object {
      // e.g. the JSON did not have the expected shape.
      throw const UnknownFailure();
    }
  }

  AppFailure _toFailure(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const NetworkFailure(),
      DioExceptionType.badResponse => const ServerFailure(),
      _ => const UnknownFailure(),
    };
  }
}
