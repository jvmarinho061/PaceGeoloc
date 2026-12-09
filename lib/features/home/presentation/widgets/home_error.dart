import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_text_styles.dart';

class HomeError extends StatelessWidget {
  const HomeError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Não foi possível carregar seus dados.',
            style: AppTextStyles.body,
          ),
          TextButton(onPressed: onRetry, child: const Text('Tentar novamente')),
        ],
      ),
    );
  }
}
