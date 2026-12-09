import '../domain/auth_failure.dart';

extension AuthFailureMessage on AuthFailure {
  String get message => switch (this) {
    AuthFailure.invalidCredentials => 'E-mail ou senha incorretos.',
    AuthFailure.invalidEmail => 'Informe um e-mail válido.',
    AuthFailure.emailAlreadyInUse => 'Já existe uma conta com este e-mail.',
    AuthFailure.weakPassword => 'Escolha uma senha mais forte.',
    AuthFailure.userDisabled => 'Esta conta foi desativada.',
    AuthFailure.tooManyRequests =>
      'Muitas tentativas. Aguarde um pouco e tente de novo.',
    AuthFailure.network => 'Sem conexão. Verifique sua internet.',
    AuthFailure.unknown => 'Algo deu errado. Tente novamente.',
  };
}
