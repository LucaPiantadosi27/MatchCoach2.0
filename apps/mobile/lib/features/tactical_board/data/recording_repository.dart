import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matchcoach_mobile/features/tactical_board/data/models/saved_recording.dart';
import 'package:matchcoach_mobile/features/tactical_board/data/models/movement_keyframe.dart';

class RecordingRepository {
  final List<SavedRecording> _local = [];

  Future<String> saveRecording({
    required String userId,
    required String name,
    required MovementRecording recording,
  }) async {
    final recordingId = DateTime.now().millisecondsSinceEpoch.toString();
    _local.add(SavedRecording(
      id: recordingId,
      userId: userId,
      name: name,
      recording: recording,
      createdAt: DateTime.now(),
    ));
    await Future.delayed(const Duration(milliseconds: 200));
    return recordingId;
  }

  Future<List<SavedRecording>> getUserRecordings(String userId) async {
    return _local.where((r) => r.userId == userId).toList();
  }

  Future<SavedRecording?> getRecording(String recordingId) async {
    try {
      return _local.firstWhere((r) => r.id == recordingId);
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteRecording(String recordingId) async {
    _local.removeWhere((r) => r.id == recordingId);
  }

  Future<void> updateRecording({
    required String recordingId,
    String? name,
  }) async {}
}

final recordingRepositoryProvider = Provider((ref) => RecordingRepository());
final userRecordingsProvider = FutureProvider.family<List<SavedRecording>, String>((ref, userId) async {
  return ref.read(recordingRepositoryProvider).getUserRecordings(userId);
});
