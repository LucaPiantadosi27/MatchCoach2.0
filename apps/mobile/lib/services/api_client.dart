import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/providers/auth_providers.dart';

const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:3001/api');

final apiClientProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: apiBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 60),
  ));
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) {
      final token = ref.read(authProvider.notifier).accessToken;
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    },
    onError: (error, handler) async {
      final canRetry = error.response?.statusCode == 401 &&
          error.requestOptions.extra['retried'] != true &&
          await ref.read(authProvider.notifier).refreshAccessToken();
      if (!canRetry) return handler.next(error);
      try {
        handler.resolve(await dio.fetch(error.requestOptions..extra['retried'] = true));
      } on DioException catch (e) {
        handler.next(e);
      }
    },
  ));
  return dio;
});
