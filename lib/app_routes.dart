abstract final class AppRoutes {
  static const home = '/';
  static const login = '/login';
  static const signUp = '$login/$signUpSegment';
  static const loading = '/carregando';

  static const signUpSegment = 'cadastro';
}
