import 'package:dio/dio.dart';

/// Fake base URL: every request is answered by the mock adapter,
/// nothing leaves the phone and no API key is needed.
const kMockBaseUrl = 'https://api.notice101.mock';

/// Creates the app's Dio client. Swapping [adapter] for Dio's default one
/// is all it would take to talk to a real server.
Dio createDioClient(HttpClientAdapter adapter) {
  return Dio(
    BaseOptions(baseUrl: kMockBaseUrl, responseType: ResponseType.json),
  )..httpClientAdapter = adapter;
}
