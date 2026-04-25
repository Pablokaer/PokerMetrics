import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/network/api_client.dart';
import '../models/auth_models.dart';

const _storage = FlutterSecureStorage();

class AuthNotifier extends AsyncNotifier<UserModel?> {
  @override
  Future<UserModel?> build() async {
    final token = await _storage.read(key: 'access_token');
    if (token == null) return null;
    // Could fetch /users/me here to validate token
    final name  = await _storage.read(key: 'user_name')  ?? '';
    final email = await _storage.read(key: 'user_email') ?? '';
    final id    = await _storage.read(key: 'user_id')    ?? '';
    return UserModel(id: id, name: name, email: email);
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final dio      = ref.read(dioProvider);
      final response = await dio.post('/auth/login', data: {
        'email': email, 'password': password,
      });
      final tokens = AuthTokens.fromJson(response.data['data']);
      await _saveTokens(tokens);
      return tokens.user;
    });
  }

  Future<void> register(String name, String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final dio      = ref.read(dioProvider);
      final response = await dio.post('/auth/register', data: {
        'name': name, 'email': email, 'password': password,
      });
      final tokens = AuthTokens.fromJson(response.data['data']);
      await _saveTokens(tokens);
      return tokens.user;
    });
  }

  Future<void> logout() async {
    await _storage.deleteAll();
    state = const AsyncData(null);
  }

  Future<void> _saveTokens(AuthTokens tokens) async {
    await Future.wait([
      _storage.write(key: 'access_token',  value: tokens.accessToken),
      _storage.write(key: 'refresh_token', value: tokens.refreshToken),
      _storage.write(key: 'user_id',       value: tokens.user.id),
      _storage.write(key: 'user_name',     value: tokens.user.name),
      _storage.write(key: 'user_email',    value: tokens.user.email),
    ]);
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, UserModel?>(AuthNotifier.new);

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).valueOrNull != null;
});
