abstract final class AppRoutes {
  static const home = '/';
  static const activity = '/atividade';
  static const goals = '/metas';
  static const profile = '/perfil';
  static const login = '/login';
  static const signUp = '$login/$signUpSegment';
  static const loading = '/carregando';
  static const run = '/correr';
  static const runCountdown = '$run/$runCountdownSegment';

  static const signUpSegment = 'cadastro';
  static const runCountdownSegment = 'contagem';
}
