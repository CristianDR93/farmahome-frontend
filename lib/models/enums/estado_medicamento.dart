enum EstadoMedicamento { ok, stockBajo, proximoCaducar, caducado }

EstadoMedicamento estadoMedicamentoFromString(String value) {
  return EstadoMedicamento.values.firstWhere(
    (e) => e.name.toUpperCase() == value.toUpperCase(),
    orElse: () => EstadoMedicamento.ok,
  );
}
