import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'api_config.dart';

part 'dio_provider.g.dart';

/// One configured HTTP client for the whole app.
///
/// Interceptors run on every request and response: here a debug logger.
/// Real apps add an auth interceptor that attaches a token and refreshes
/// it on 401 (week 10 shows the Firebase variant).
@riverpod
Dio dio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {'accept': 'application/json'},
    ),
  );
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (o) => debugPrint('$o'),
      ),
    );
  }
  return dio;
}
