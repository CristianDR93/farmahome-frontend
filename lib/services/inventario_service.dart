import 'api_service.dart';
import '../config/api_config.dart';
import '../models/inventario.dart';

class InventarioService {
  static Future<List<InventarioModel>> getInventario() async {
    final response = await ApiService.get(ApiConfig.inventario);
    if (response.statusCode == 200) {
      final list = ApiService.decodeList(response);
      return list.map((e) => InventarioModel.fromJson(e)).toList();
    }
    return [];
  }

  static Future<List<InventarioModel>> getAlertas() async {
    final response = await ApiService.get(ApiConfig.inventarioAlertas);
    if (response.statusCode == 200) {
      final list = ApiService.decodeList(response);
      return list.map((e) => InventarioModel.fromJson(e)).toList();
    }
    return [];
  }

  static Future<Map<String, dynamic>> add(Map<String, dynamic> data) async {
    final response = await ApiService.post(ApiConfig.inventario, body: data);
    if (response.statusCode == 201) {
      return {'success': true, 'inventario': InventarioModel.fromJson(ApiService.decodeResponse(response))};
    }
    return {'success': false, 'error': ApiService.extractError(response)};
  }

  static Future<Map<String, dynamic>> consumir(int id, int cantidadARestar) async {
    final response = await ApiService.patch(
      '${ApiConfig.inventario}/$id/consumir',
      body: {'cantidadARestar': cantidadARestar},
    );
    if (response.statusCode == 200) {
      return {'success': true, 'inventario': InventarioModel.fromJson(ApiService.decodeResponse(response))};
    }
    return {'success': false, 'error': ApiService.extractError(response)};
  }

  static Future<bool> delete(int id) async {
    final response = await ApiService.delete('${ApiConfig.inventario}/$id');
    return response.statusCode == 204;
  }
}
