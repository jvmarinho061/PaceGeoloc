import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';

class PaceWordmark extends StatelessWidget {
  const PaceWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    // a seta só porque há uma página aberta por cima dela.
    final canPop = ModalRoute.of(context)?.canPop ?? false;

    return Row(
      spacing: 6,
      children: [
        if (canPop) const _BackButton(),
        const AppIcon(AppIcons.paceSymbol),
        const Expanded(child: Text('PACE', style: AppTextStyles.brand)),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => Navigator.of(context).maybePop(),
      tooltip: 'Voltar',
      icon: const Icon(Icons.arrow_back),
      color: AppColors.textPrimary,
      padding: EdgeInsets.zero,
      // O ícone fica alinhado à esquerda com o conteúdo da página.
      alignment: Alignment.centerLeft,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
