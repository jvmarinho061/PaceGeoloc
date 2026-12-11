import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/page_header.dart';
import 'settings_tile.dart';

class ProfileContent extends StatelessWidget {
  const ProfileContent({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: AppInsets.page,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xxl,
        children: [
          const PageHeader(
            title: 'Perfil',
            subtitle: 'Gerencie suas informações e preferências.',
          ),
          const _Section(
            title: 'INFORMAÇÕES DO PERFIL',
            child: SettingsTile(
              icon: AppIcons.mail,
              title: 'Dados do seu perfil',
              subtitle: 'Gerencie os dados do seu perfil',
            ),
          ),
          const _Section(
            title: 'PRIVACIDADE',
            child: SettingsTile(
              icon: AppIcons.lock,
              title: 'Privacidade e dados',
              subtitle: 'Gerencie suas permissões',
            ),
          ),
          SettingsTile(
            icon: AppIcons.logout,
            title: 'Sair da conta',
            subtitle: 'Encerrar sua sessão no Pace',
            onTap: onSignOut,
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(title, style: AppTextStyles.overline),
        child,
      ],
    );
  }
}
