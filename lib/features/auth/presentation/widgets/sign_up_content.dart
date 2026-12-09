import 'package:flutter/widgets.dart';

import '../../../../core/widgets/pace_wordmark.dart';
import '../sign_up_state.dart';
import 'auth_intro_card.dart';
import 'auth_page_layout.dart';
import 'auth_switch_prompt.dart';
import 'google_auth_section.dart';
import 'sign_up_form.dart';

class SignUpContent extends StatelessWidget {
  const SignUpContent({
    super.key,
    required this.state,
    required this.onSignUp,
    required this.onGoogleSignUp,
    required this.onSignIn,
  });

  final SignUpState state;
  final void Function(String name, String email, String password) onSignUp;
  final VoidCallback onGoogleSignUp;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return AuthPageLayout(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      footer: AuthSwitchPrompt(
        question: 'Já tem conta?',
        action: 'Entrar',
        onPressed: onSignIn,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 20,
            children: [
              PaceWordmark(),
              AuthIntroCard(
                overline: 'CADASTRO',
                title: 'Crie sua conta',
                description:
                    'Registre suas corridas e acompanhe suas metas com o Pace.',
                padding: EdgeInsets.all(20),
                descriptionMaxWidth: 250,
              ),
            ],
          ),
          SignUpForm(state: state, onSignUp: onSignUp),
          GoogleAuthSection(
            isLoading: state.isRunning(SignUpAction.google),
            onPressed: state is SignUpSubmitting ? null : onGoogleSignUp,
          ),
        ],
      ),
    );
  }
}
