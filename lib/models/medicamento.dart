class MedicamentoModel {
  final int id;
  final String cn;
  final String nombre;
  final String principioActivo;
  final String laboratorio;
  final String? formaFarmaceutica;
  final String? viaAdministracion;
  final String? dosis;
  final String? tipoPrescripcion;
  final bool requiereReceta;

  MedicamentoModel({
    required this.id,
    required this.cn,
    required this.nombre,
    required this.principioActivo,
    required this.laboratorio,
    this.formaFarmaceutica,
    this.viaAdministracion,
    this.dosis,
    this.tipoPrescripcion,
    required this.requiereReceta,
  });

  factory MedicamentoModel.fromJson(Map<String, dynamic> json) {
    return MedicamentoModel(
      id: json['id'],
      cn: json['cn'],
      nombre: json['nombre'],
      principioActivo: json['principioActivo'],
      laboratorio: json['laboratorio'],
      formaFarmaceutica: json['formaFarmaceutica'],
      viaAdministracion: json['viaAdministracion'],
      dosis: json['dosis'],
      tipoPrescripcion: json['tipoPrescripcion'],
      requiereReceta: json['requiereReceta'] ?? false,
    );
  }
}
