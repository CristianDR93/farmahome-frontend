import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {
  static String? _token;
  static Future<void> Function()? onUnauthorized;

  static Future<String?> getToken() async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('jwt_token');
    return _token;
  }

  static Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  static Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  static Future<Map<String, String>> _headers() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Uri _uri(String path, [Map<String, String>? queryParams]) {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams);
    }
    return uri;
  }

  static Future<void> _handleAuthError(http.Response response) async {
    if (response.statusCode == 401) {
      await clearToken();
      onUnauthorized?.call();
    }
  }

  static Future<http.Response> get(String path, {Map<String, String>? queryParams}) async {
    final headers = await _headers();
    final response = await http.get(_uri(path, queryParams), headers: headers);
    await _handleAuthError(response);
    return response;
  }

  static Future<http.Response> post(String path, {Object? body}) async {
    final headers = await _headers();
    final response = await http.post(_uri(path), headers: headers, body: body != null ? jsonEncode(body) : null);
    await _handleAuthError(response);
    return response;
  }

  static Future<http.Response> patch(String path, {Object? body}) async {
    final headers = await _headers();
    final response = await http.patch(_uri(path), headers: headers, body: body != null ? jsonEncode(body) : null);
    await _handleAuthError(response);
    return response;
  }

  static Future<http.Response> delete(String path) async {
    final headers = await _headers();
    final response = await http.delete(_uri(path), headers: headers);
    await _handleAuthError(response);
    return response;
  }

  static Map<String, dynamic> decodeResponse(http.Response response) {
    if (response.body.isEmpty) return {};
    return jsonDecode(response.body);
  }

  static List<dynamic> decodeList(http.Response response) {
    if (response.body.isEmpty) return [];
    return jsonDecode(response.body);
  }

  static String extractError(http.Response response) {
    try {
      final body = decodeResponse(response);
      final message = body['message'] ?? body['error'];
      if (message != null) return message.toString();
      final errors = body['errors'];
      if (errors is Map) {
        return errors.values.first.toString();
      }
      if (errors is List && errors.isNotEmpty) {
        return errors.first.toString();
      }
      switch (response.statusCode) {
        case 400:
          return 'Datos invalidos. Revisa los campos.';
        case 401:
          return 'Sesion expirada. Inicia sesion de nuevo.';
        case 403:
          return 'No tienes permiso para esta accion.';
        case 404:
          return 'Recurso no encontrado.';
        case 500:
          return 'Error del servidor. Intentalo mas tarde.';
        default:
          return 'Error desconocido (${response.statusCode})';
      }
    } catch (_) {
      return 'Error de conexion';
    }
  }
}
