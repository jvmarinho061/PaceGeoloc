enum AuthFailure implements Exception {
  invalidCredentials,
  invalidEmail,
  emailAlreadyInUse,
  weakPassword,
  userDisabled,
  tooManyRequests,
  network,
  unknown,
}
