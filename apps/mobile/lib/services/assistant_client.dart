import 'package:dio/dio.dart';
import 'api_client.dart';

class AssistantClient {
  late final Dio _dio;

  AssistantClient({Dio? dio, String? baseUrl}) {
    _dio = dio ??
        Dio(
          BaseOptions(
            baseUrl: baseUrl ?? apiBaseUrl,
            headers: {'Content-Type': 'application/json'},
          ),
        );
  }

  Future<Map<String, dynamic>> ask({
    required String channel,
    required String question,
    String? schemeId,
    String? matchContext,
  }) async {
    final body = {
      'channel': channel,
      'question': question,
      'schemeId': ?schemeId,
      'matchContext': ?matchContext,
    };

    final response = await _dio.post<Map<String, dynamic>>(
      '/assistant/ask',
      data: body,
    );

    return response.data ?? {'answer': 'Nessuna risposta'};
  }
}
