import 'enums/unidad_medida.dart';
import 'enums/estado_medicamento.dart';

class InventarioModel {
  final int id;
  final int medicamentoId;
  final String cn;
  final String nombreMedicamento;
  final String principioActivo;
  final String? laboratorio;
  final int cantidad;
  final UnidadMedida unidadMedida;
  final String? caducidad;
  final String? notas;
  final String fechaRegistro;
  final EstadoMedicamento estado;

  InventarioModel({
    required this.id,
    required this.medicamentoId,
    required this.cn,
    required this.nombreMedicamento,
    required this.principioActivo,
    this.laboratorio,
    required this.cantidad,
    required this.unidadMedida,
    this.caducidad,
    this.notas,
    required this.fechaRegistro,
    required this.estado,
  });

  factory InventarioModel.fromJson(Map<String, dynamic> json) {
    return InventarioModel(
      id: json['id'],
      medicamentoId: json['medicamentoId'],
      cn: json['cn'],
      nombreMedicamento: json['nombreMedicamento'],
      principioActivo: json['principioActivo'],
      laboratorio: json['laboratorio'],
      cantidad: json['cantidad'],
      unidadMedida: unidadMedidaFromString(json['unidadMedida']),
      caducidad: json['caducidad'],
      notas: json['notas'],
      fechaRegistro: json['fechaRegistro'],
      estado: estadoMedicamentoFromString(json['estado']),
    );
  }
}
