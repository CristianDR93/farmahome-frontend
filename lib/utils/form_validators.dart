class FormValidators {
  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Introduce tu email';
    if (!value.contains('@') || !value.contains('.')) return 'Email no valido';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Introduce una contrasena';
    if (value.length < 6) return 'Minimo 6 caracteres';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value != password) return 'Las contrasenas no coinciden';
    return null;
  }

  static String? required(String? value, [String field = 'Este campo']) {
    if (value == null || value.isEmpty) return '$field es obligatorio';
    return null;
  }

  static String? number(String? value, [String field = 'Este campo']) {
    if (value == null || value.isEmpty) return '$field es obligatorio';
    if (int.tryParse(value) == null) return '$field debe ser un numero';
    return null;
  }

  static String? positiveInt(String? value, [String field = 'Este campo']) {
    if (value == null || value.isEmpty) return '$field es obligatorio';
    final n = int.tryParse(value);
    if (n == null || n < 1) return '$field debe ser un numero positivo';
    return null;
  }
}
