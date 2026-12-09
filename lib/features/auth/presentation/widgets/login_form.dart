import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../auth_validators.dart';
import '../login_state.dart';
import 'auth_button.dart';
import 'auth_text_field.dart';
import 'login_feedback.dart';
import 'password_field.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({
    super.key,
    required this.state,
    required this.onSignIn,
    required this.onForgotPassword,
  });

  final LoginState state;
  final void Function(String email, String password) onSignIn;
  final ValueChanged<String> onForgotPassword;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailKey = GlobalKey<FormFieldState<String>>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String get _email => _emailController.text.trim();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signIn() {
    if (_formKey.currentState!.validate()) {
      widget.onSignIn(_email, _passwordController.text);
    }
  }

  void _resetPassword() {
    if (_emailKey.currentState!.validate()) widget.onForgotPassword(_email);
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = widget.state is LoginSubmitting;

    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthTextField(
              fieldKey: _emailKey,
              label: 'E-mail',
              hint: 'voce@exemplo.com',
              controller: _emailController,
              validator: AuthValidators.email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
            ),
            const SizedBox(height: 16),
            PasswordField(
              hint: 'Digite sua senha',
              controller: _passwordController,
              validator: AuthValidators.password,
              autofillHints: const [AutofillHints.password],
              onSubmitted: _signIn,
            ),
            const SizedBox(height: 2),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: isSubmitting ? null : _resetPassword,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 48),
                ),
                child: const Text(
                  'Esqueceu a senha?',
                  style: AppTextStyles.link,
                ),
              ),
            ),
            const SizedBox(height: 6),
            LoginFeedback(state: widget.state),
            AuthButton.primary(
              label: 'Entrar',
              isLoading: widget.state.isRunning(LoginAction.email),
              onPressed: isSubmitting ? null : _signIn,
            ),
          ],
        ),
      ),
    );
  }
}
