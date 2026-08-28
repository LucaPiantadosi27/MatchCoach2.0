import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserModel {
  final String id;
  final String email;
  final String name;
  final int schemesCount;

  const UserModel({
    required this.id,
    required this.email,
    this.name = '',
    this.schemesCount = 0,
  });

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    int? schemesCount,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      schemesCount: schemesCount ?? this.schemesCount,
    );
  }

  Future<void> incrementSchemesCount() async {}
}

class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  AuthNotifier() : super(const AsyncValue.data(null));

  Future<void> signIn(String email, String password) async {}
  Future<void> signUp(String email, String password) async {}
  Future<void> signOut() async {}

  UserModel? get valueOrNull => state.valueOrNull;
}

final authProvider = StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  return AuthNotifier();
});

final userProvider = FutureProvider<UserModel?>((ref) async {
  return ref.watch(authProvider).valueOrNull;
});
