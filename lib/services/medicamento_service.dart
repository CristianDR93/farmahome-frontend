import 'api_service.dart';
import '../config/api_config.dart';
import '../models/medicamento.dart';

class MedicamentoService {
  static Future<Map<String, dynamic>> buscar(String cn) async {
    try {
      final response = await ApiService.get(
        ApiConfig.medicamentosBuscar,
        queryParams: {'cn': cn},
      );

      if (response.statusCode == 200) {
        final data = ApiService.decodeResponse(response);
        return {'success': true, 'medicamento': MedicamentoModel.fromJson(data)};
      } else {
        return {'success': false, 'error': ApiService.extractError(response)};
      }
    } catch (e) {
      return {'success': false, 'error': 'No se pudo conectar al servidor. Verifica tu conexion.'};
    }
  }

  static Future<Map<String, dynamic>> buscarPorNombre(String nombre) async {
    try {
      final response = await ApiService.get(
        ApiConfig.medicamentosBuscarNombre,
        queryParams: {'nombre': nombre},
      );

      if (response.statusCode == 200) {
        final body = response.body;
        if (body.isEmpty) return {'success': true, 'medicamentos': <MedicamentoModel>[]};
        final decoded = (body as Object);
        List<dynamic> rawList;
        if (decoded is List) {
          rawList = decoded;
        } else if (decoded is Map && decoded.containsKey('medicamentos')) {
          rawList = decoded['medicamentos'] as List;
        } else {
          rawList = [decoded];
        }
        final medicamentos = rawList
            .map((e) => MedicamentoModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        return {'success': true, 'medicamentos': medicamentos};
      } else {
        return {'success': false, 'error': ApiService.extractError(response)};
      }
    } catch (e) {
      return {'success': false, 'error': 'No se pudo conectar al servidor. Verifica tu conexion.'};
    }
  }
}
