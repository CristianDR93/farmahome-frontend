class RecetaModel {
  final int id;
  final int medicamentoId;
  final String cn;
  final String nombreMedicamento;
  final String principioActivo;
  final int dosisCantidad;
  final String dosisUnidad;
  final String? dosisNota;
  final int frecuenciaHoras;
  final String horaPrimeraToma;
  final bool activa;
  final String? fechaInicio;
  final String? fechaFin;
  final String? notas;
  final String fechaRegistro;
  final String? proximaToma;

  RecetaModel({
    required this.id,
    required this.medicamentoId,
    required this.cn,
    required this.nombreMedicamento,
    required this.principioActivo,
    required this.dosisCantidad,
    required this.dosisUnidad,
    this.dosisNota,
    required this.frecuenciaHoras,
    required this.horaPrimeraToma,
    required this.activa,
    this.fechaInicio,
    this.fechaFin,
    this.notas,
    required this.fechaRegistro,
    this.proximaToma,
  });

  factory RecetaModel.fromJson(Map<String, dynamic> json) {
    return RecetaModel(
      id: json['id'],
      medicamentoId: json['medicamentoId'],
      cn: json['cn'],
      nombreMedicamento: json['nombreMedicamento'],
      principioActivo: json['principioActivo'],
      dosisCantidad: json['dosisCantidad'],
      dosisUnidad: json['dosisUnidad'],
      dosisNota: json['dosisNota'],
      frecuenciaHoras: json['frecuenciaHoras'],
      horaPrimeraToma: json['horaPrimeraToma'],
      activa: json['activa'] ?? true,
      fechaInicio: json['fechaInicio'],
      fechaFin: json['fechaFin'],
      notas: json['notas'],
      fechaRegistro: json['fechaRegistro'],
      proximaToma: json['proximaToma'],
    );
  }
}
