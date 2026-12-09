import 'package:flutter/widgets.dart';

import '../../../../core/widgets/pace_wordmark.dart';
import '../login_state.dart';
import 'auth_intro_card.dart';
import 'auth_page_layout.dart';
import 'auth_switch_prompt.dart';
import 'google_auth_section.dart';
import 'login_form.dart';

class LoginContent extends StatelessWidget {
  const LoginContent({
    super.key,
    required this.state,
    required this.onSignIn,
    required this.onGoogleSignIn,
    required this.onForgotPassword,
    required this.onCreateAccount,
  });

  final LoginState state;
  final void Function(String email, String password) onSignIn;
  final VoidCallback onGoogleSignIn;
  final ValueChanged<String> onForgotPassword;
  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) {
    return AuthPageLayout(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      footer: AuthSwitchPrompt(
        question: 'Não tem conta?',
        action: 'Criar conta',
        onPressed: onCreateAccount,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 28,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 22,
            children: [
              PaceWordmark(),
              AuthIntroCard(
                overline: 'ACESSO À CONTA',
                title: 'Bom ter você de volta',
                description: 'Entre para acompanhar suas corridas e metas.',
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 23),
                descriptionMaxWidth: 280,
              ),
            ],
          ),
          LoginForm(
            state: state,
            onSignIn: onSignIn,
            onForgotPassword: onForgotPassword,
          ),
          GoogleAuthSection(
            isLoading: state.isRunning(LoginAction.google),
            onPressed: state is LoginSubmitting ? null : onGoogleSignIn,
          ),
        ],
      ),
    );
  }
}
