import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matchcoach_mobile/features/tactical_board/data/models/saved_recording.dart';
import 'package:matchcoach_mobile/features/tactical_board/data/models/movement_keyframe.dart';
import 'package:matchcoach_mobile/services/api_client.dart';

class RecordingRepository {
  final Dio _dio;

  RecordingRepository(this._dio);

  Future<String> saveRecording({
    required String userId,
    required String name,
    required MovementRecording recording,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>('/schemes', data: {
      'name': name,
      'type': 'RECORDING',
      'boardState': _boardStateOf(recording),
      'recording': recording.toJson(),
    });
    return res.data!['id'] as String;
  }

  Future<List<SavedRecording>> getUserRecordings(String userId) async {
    final res = await _dio.get<List<dynamic>>('/schemes');
    return res.data!
        .cast<Map<String, dynamic>>()
        .where((s) => s['type'] == 'RECORDING')
        .map(_fromScheme)
        .toList();
  }

  Future<SavedRecording?> getRecording(String recordingId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/schemes/$recordingId');
      return _fromScheme(res.data!);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<void> deleteRecording(String recordingId) async {
    await _dio.delete<void>('/schemes/$recordingId');
  }

  Future<void> updateRecording({
    required String recordingId,
    String? name,
  }) async {
    if (name == null) return;
    await _dio.put<void>('/schemes/$recordingId', data: {'name': name});
  }

  SavedRecording _fromScheme(Map<String, dynamic> scheme) {
    return SavedRecording(
      id: scheme['id'] as String,
      userId: scheme['userId'] as String,
      name: scheme['name'] as String,
      recording: MovementRecording.fromJson(scheme['recording'] as Map<String, dynamic>),
      createdAt: DateTime.parse(scheme['createdAt'] as String),
    );
  }

  Map<String, dynamic> _boardStateOf(MovementRecording recording) {
    final initial = <String, MovementKeyframe>{};
    for (final keyframe in recording.keyframes) {
      initial.putIfAbsent(keyframe.playerId, () => keyframe);
    }
    return {
      'version': '2.0',
      'players': [
        for (final k in initial.values)
          {'id': k.playerId, 'x': k.position.dx, 'y': k.position.dy, 'rotation': k.rotation},
      ],
      'paths': [],
    };
  }
}

final recordingRepositoryProvider = Provider((ref) => RecordingRepository(ref.watch(apiClientProvider)));
final userRecordingsProvider = FutureProvider.family<List<SavedRecording>, String>((ref, userId) async {
  return ref.read(recordingRepositoryProvider).getUserRecordings(userId);
});
final savedRecordingProvider = FutureProvider.family<SavedRecording?, String>((ref, recordingId) async {
  return ref.read(recordingRepositoryProvider).getRecording(recordingId);
});
