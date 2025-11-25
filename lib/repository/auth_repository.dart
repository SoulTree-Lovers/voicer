import 'package:voicer/core/util/storage_util.dart';
import 'package:voicer/model/auth.dart';
import 'api_client.dart';

class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository(this._apiClient);

  Future<LoginResponse> login(String email, String password) async {
    final response = await _apiClient.login(
      LoginRequest(email: email, password: password),
    );
    
    // 토큰 저장
    await StorageUtil.saveAccessToken(response.accessToken);
    await StorageUtil.saveRefreshToken(response.refreshToken);
    await StorageUtil.saveUserId(response.user.id);
    
    return response;
  }

  Future<LoginResponse> register(
    String email,
    String password, {
    String? name,
  }) async {
    final response = await _apiClient.register(
      RegisterRequest(email: email, password: password, name: name),
    );
    
    // 토큰 저장
    await StorageUtil.saveAccessToken(response.accessToken);
    await StorageUtil.saveRefreshToken(response.refreshToken);
    await StorageUtil.saveUserId(response.user.id);
    
    return response;
  }

  Future<void> logout() async {
    await StorageUtil.clearAll();
  }

  Future<bool> isAuthenticated() async {
    final token = await StorageUtil.getAccessToken();
    return token != null;
  }
}

