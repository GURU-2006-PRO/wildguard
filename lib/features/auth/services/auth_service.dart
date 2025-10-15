import '../../core/services/base_api_service.dart';
import '../../core/config/api_config.dart';
import '../../core/storage/secure_storage.dart';
import '../models/auth_response.dart';

class AuthService extends BaseApiService {
  final SecureStorage _storage = SecureStorage();

  Future<AuthResponse> login(String email, String password) async {
    final response = await post(
      ApiConfig.login,
      body: {
        'email': email,
        'password': password,
      },
    );

    final authResponse = AuthResponse.fromJson(response);
    await _storage.saveAuthToken(authResponse.token);
    await _storage.saveUserData(authResponse.userData.toString());
    
    return authResponse;
  }

  Future<AuthResponse> register(String email, String password, String name, String role) async {
    final response = await post(
      ApiConfig.register,
      body: {
        'email': email,
        'password': password,
        'name': name,
        'role': role,
      },
    );

    final authResponse = AuthResponse.fromJson(response);
    await _storage.saveAuthToken(authResponse.token);
    await _storage.saveUserData(authResponse.userData.toString());
    
    return authResponse;
  }

  Future<void> logout() async {
    await _storage.clearAll();
  }
}