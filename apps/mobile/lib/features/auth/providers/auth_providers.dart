import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/api_client.dart';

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
  final Ref _ref;
  String? _accessToken;
  String? _refreshToken;

  AuthNotifier(this._ref) : super(const AsyncValue.data(null));

  String? get accessToken => _accessToken;

  UserModel? get valueOrNull => state.valueOrNull;

  Future<void> signIn(String email, String password) =>
      _authenticate('/auth/login', {'email': email, 'password': password});

  Future<void> signUp(String email, String password) =>
      _authenticate('/auth/register', {'email': email, 'password': password});

  Future<void> signOut() async {
    await _ref.read(apiClientProvider).post<void>('/auth/logout').then<void>((_) {}).onError<DioException>((_, _) {});
    _clear();
  }

  Future<bool> refreshAccessToken() async {
    final refresh = _refreshToken;
    if (refresh == null) return false;
    try {
      final res = await Dio(BaseOptions(baseUrl: apiBaseUrl)).post<Map<String, dynamic>>(
        '/auth/refresh',
        options: Options(headers: {'Authorization': 'Bearer $refresh'}),
      );
      _setTokens(res.data!);
      return true;
    } on DioException {
      _clear();
      return false;
    }
  }

  Future<void> _authenticate(String path, Map<String, dynamic> body) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final res = await _ref.read(apiClientProvider).post<Map<String, dynamic>>(path, data: body);
      _setTokens(res.data!);
      return _loadProfile();
    });
  }

  Future<UserModel> _loadProfile() async {
    final res = await _ref.read(apiClientProvider).get<Map<String, dynamic>>('/auth/me');
    final json = res.data!;
    final name = [json['firstName'], json['lastName']].whereType<String>().join(' ');
    return UserModel(id: json['id'] as String, email: json['email'] as String, name: name);
  }

  void _setTokens(Map<String, dynamic> json) {
    _accessToken = json['accessToken'] as String;
    _refreshToken = json['refreshToken'] as String;
  }

  void _clear() {
    _accessToken = null;
    _refreshToken = null;
    state = const AsyncValue.data(null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  return AuthNotifier(ref);
});

final userProvider = FutureProvider<UserModel?>((ref) async {
  return ref.watch(authProvider).valueOrNull;
});
