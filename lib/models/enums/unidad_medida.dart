enum UnidadMedida {
  pastilla,
  capsula,
  sobre,
  ml,
  gotas,
  gramos,
  inyeccion,
  crema,
  spray,
}

UnidadMedida unidadMedidaFromString(String value) {
  return UnidadMedida.values.firstWhere(
    (e) => e.name.toUpperCase() == value.toUpperCase(),
    orElse: () => UnidadMedida.pastilla,
  );
}
