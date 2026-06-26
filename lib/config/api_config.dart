class ApiConfig {
  static const String baseUrl = 'http://localhost:8081';

  static const String authLogin = '/api/auth/login';
  static const String authRegister = '/api/auth/register';
  static const String userMe = '/api/user/me';

  static const String medicamentosBuscar = '/api/medicamentos/buscar';
  static const String medicamentosBuscarNombre = '/api/medicamentos/buscar-nombre';

  static const String recetas = '/api/recetas';
  static const String recetasProximas = '/api/recetas/proximas';

  static const String inventario = '/api/inventario';
  static const String inventarioAlertas = '/api/inventario/alertas';
}
