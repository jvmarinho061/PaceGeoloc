abstract final class AuthValidators {
  static const newPasswordMinLength = 8;

  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? name(String? value) =>
      (value?.trim() ?? '').isEmpty ? 'Informe seu nome.' : null;

  static String? email(String? value) =>
      _emailPattern.hasMatch(value?.trim() ?? '')
      ? null
      : 'Informe um e-mail válido.';

  static String? password(String? value) =>
      value == null || value.isEmpty ? 'Informe sua senha.' : null;

  static String? newPassword(String? value) =>
      (value?.length ?? 0) < newPasswordMinLength
      ? 'A senha precisa ter pelo menos $newPasswordMinLength caracteres.'
      : null;
}
