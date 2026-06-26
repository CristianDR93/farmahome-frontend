import 'api_service.dart';
import '../config/api_config.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await ApiService.post(
      ApiConfig.authLogin,
      body: {'email': email, 'password': password},
    );

    if (response.statusCode == 200) {
      final data = ApiService.decodeResponse(response);
      final token = data['token'] as String;
      await ApiService.setToken(token);
      return {'success': true, 'token': token};
    } else {
      return {'success': false, 'error': ApiService.extractError(response)};
    }
  }

  static Future<Map<String, dynamic>> register(String email, String password, String nombre) async {
    final response = await ApiService.post(
      ApiConfig.authRegister,
      body: {'email': email, 'password': password, 'nombre': nombre},
    );

    if (response.statusCode == 200) {
      final data = ApiService.decodeResponse(response);
      final token = data['token'] as String;
      await ApiService.setToken(token);
      return {'success': true, 'token': token};
    } else {
      return {'success': false, 'error': ApiService.extractError(response)};
    }
  }

  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final response = await ApiService.get(ApiConfig.userMe);

    if (response.statusCode == 200) {
      return ApiService.decodeResponse(response);
    } else if (response.statusCode == 401) {
      await ApiService.clearToken();
      return null;
    }
    return null;
  }

  static Future<void> logout() async {
    await ApiService.clearToken();
  }

  static Future<bool> hasToken() async {
    final token = await ApiService.getToken();
    return token != null && token.isNotEmpty;
  }
}
