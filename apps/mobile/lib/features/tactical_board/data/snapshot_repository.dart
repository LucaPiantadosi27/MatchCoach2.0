import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matchcoach_mobile/features/tactical_board/data/models/saved_snapshot.dart';

class SnapshotRepository {
  final List<SavedSnapshot> _local = [];

  Future<String> saveSnapshot({
    required String userId,
    required String name,
    required List<int> imageBytes,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _local.add(SavedSnapshot(
      id: id,
      userId: userId,
      name: name,
      imageBase64: base64Encode(imageBytes),
      createdAt: DateTime.now(),
    ));
    return id;
  }

  Future<List<SavedSnapshot>> getUserSnapshots(String userId) async {
    return _local.where((s) => s.userId == userId).toList();
  }

  Future<void> deleteSnapshot(String snapshotId) async {
    _local.removeWhere((s) => s.id == snapshotId);
  }
}

final snapshotRepositoryProvider = Provider((ref) => SnapshotRepository());
final userSnapshotsProvider = FutureProvider.family<List<SavedSnapshot>, String>((ref, userId) async {
  return ref.read(snapshotRepositoryProvider).getUserSnapshots(userId);
});
