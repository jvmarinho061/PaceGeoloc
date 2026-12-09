import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app_routes.dart';
import 'sign_up_store.dart';
import 'widgets/sign_up_content.dart';

class SignUpPage extends ConsumerWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(signUpStoreProvider.notifier);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SafeArea(
          child: SignUpContent(
            state: ref.watch(signUpStoreProvider),
            onSignUp: store.signUpWithEmail,
            onGoogleSignUp: store.signUpWithGoogle,
            onSignIn: () => context.go(AppRoutes.login),
          ),
        ),
      ),
    );
  }
}
