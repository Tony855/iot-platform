import '../api/auth_api.dart';
import '../models/user.dart';
import '../../core/utils/storage.dart';

class AuthRepository {
  final AuthApi _api;

  AuthRepository(this._api);

  Future<User> login({
    required String username,
    required String password,
  }) async {
    final response = await _api.login(
      username: username,
      password: password,
    );
    final token = response['token'] as String;
    await Storage.setToken(token);
    final userData = response['user'] as Map<String, dynamic>;
    return User.fromJson(userData);
  }

  Future<User> register({
    required String username,
    required String password,
    required String phone,
    required String email,
  }) async {
    final response = await _api.register(
      username: username,
      password: password,
      phone: phone,
      email: email,
    );
    final token = response['token'] as String;
    await Storage.setToken(token);
    final userData = response['user'] as Map<String, dynamic>;
    return User.fromJson(userData);
  }

  Future<void> logout() async {
    try {
      await _api.logout();
    } finally {
      await Storage.removeToken();
    }
  }

  Future<User> getCurrentUser() async {
    return await _api.getCurrentUser();
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _api.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await _api.resetPassword(
      email: email,
      code: code,
      newPassword: newPassword,
    );
  }

  bool get isLoggedIn => Storage.getToken() != null;
}
