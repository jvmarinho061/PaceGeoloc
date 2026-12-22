import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/confirmation_dialog.dart';
import '../../auth/auth_providers.dart';
import '../../auth/domain/auth_failure.dart';
import '../../auth/presentation/auth_failure_message.dart';
import 'widgets/profile_content.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  // Sem navegação aqui: ao encerrar a sessão, o redirect leva ao login.
  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Sair da conta?',
      message: 'Você precisará entrar novamente para ver suas corridas.',
      confirmLabel: 'Sair',
    );
    if (!confirmed) return;

    try {
      await ref.read(authRepositoryProvider).signOut();
    } on AuthFailure catch (failure) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ProfileContent(onSignOut: () => _signOut(context, ref)),
      ),
    );
  }
}
