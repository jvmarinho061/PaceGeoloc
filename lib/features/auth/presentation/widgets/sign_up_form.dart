import 'package:material_ui/material_ui.dart';

import '../auth_validators.dart';
import '../sign_up_state.dart';
import 'auth_button.dart';
import 'auth_text_field.dart';
import 'password_field.dart';
import 'sign_up_feedback.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key, required this.state, required this.onSignUp});

  final SignUpState state;
  final void Function(String name, String email, String password) onSignUp;

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signUp() {
    if (!_formKey.currentState!.validate()) return;

    widget.onSignUp(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthTextField(
              label: 'Nome',
              hint: 'Como você quer ser chamado?',
              controller: _nameController,
              validator: AuthValidators.name,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
            ),
            const SizedBox(height: 14),
            AuthTextField(
              label: 'E-mail',
              hint: 'voce@exemplo.com',
              controller: _emailController,
              validator: AuthValidators.email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
            ),
            const SizedBox(height: 14),
            PasswordField(
              hint: 'Crie uma senha',
              helperText:
                  'Use pelo menos ${AuthValidators.newPasswordMinLength} '
                  'caracteres.',
              controller: _passwordController,
              validator: AuthValidators.newPassword,
              autofillHints: const [AutofillHints.newPassword],
              onSubmitted: _signUp,
            ),
            const SizedBox(height: 20),
            SignUpFeedback(state: widget.state),
            AuthButton.primary(
              label: 'Criar conta',
              isLoading: widget.state.isRunning(SignUpAction.email),
              onPressed: widget.state is SignUpSubmitting ? null : _signUp,
            ),
          ],
        ),
      ),
    );
  }
}
