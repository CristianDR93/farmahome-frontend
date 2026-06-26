import 'api_service.dart';
import '../config/api_config.dart';
import '../models/receta.dart';

class RecetaService {
  static Future<List<RecetaModel>> getRecetas() async {
    final response = await ApiService.get(ApiConfig.recetas);
    if (response.statusCode == 200) {
      final list = ApiService.decodeList(response);
      return list.map((e) => RecetaModel.fromJson(e)).toList();
    }
    return [];
  }

  static Future<List<RecetaModel>> getProximas() async {
    final response = await ApiService.get(ApiConfig.recetasProximas);
    if (response.statusCode == 200) {
      final list = ApiService.decodeList(response);
      return list.map((e) => RecetaModel.fromJson(e)).toList();
    }
    return [];
  }

  static Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final response = await ApiService.post(ApiConfig.recetas, body: data);
    if (response.statusCode == 201) {
      return {'success': true, 'receta': RecetaModel.fromJson(ApiService.decodeResponse(response))};
    }
    return {'success': false, 'error': ApiService.extractError(response)};
  }

  static Future<Map<String, dynamic>> update(int id, Map<String, dynamic> data) async {
    final response = await ApiService.patch('${ApiConfig.recetas}/$id', body: data);
    if (response.statusCode == 200) {
      return {'success': true, 'receta': RecetaModel.fromJson(ApiService.decodeResponse(response))};
    }
    return {'success': false, 'error': ApiService.extractError(response)};
  }

  static Future<Map<String, dynamic>> toggle(int id) async {
    final response = await ApiService.patch('${ApiConfig.recetas}/$id/toggle');
    if (response.statusCode == 200) {
      return {'success': true, 'receta': RecetaModel.fromJson(ApiService.decodeResponse(response))};
    }
    return {'success': false, 'error': ApiService.extractError(response)};
  }

  static Future<bool> delete(int id) async {
    final response = await ApiService.delete('${ApiConfig.recetas}/$id');
    return response.statusCode == 204;
  }
}
