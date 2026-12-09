abstract final class LoginValidators {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? email(String? value) =>
      _emailPattern.hasMatch(value?.trim() ?? '')
      ? null
      : 'Informe um e-mail válido.';

  static String? password(String? value) =>
      value == null || value.isEmpty ? 'Informe sua senha.' : null;
}
