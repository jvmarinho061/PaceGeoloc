import 'package:material_ui/material_ui.dart';

import '../../../../core/formatters/date_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/pace_wordmark.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.runnerName,
    required this.today,
    required this.onRunPressed,
  });

  final String runnerName;
  final DateTime today;
  final VoidCallback onRunPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 9,
      children: [
        Row(
          children: [
            const Expanded(child: PaceWordmark()),
            Text(DateFormatter.shortDate(today), style: AppTextStyles.date),
          ],
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(child: _Greeting(runnerName: runnerName)),
            _RunButton(onPressed: onRunPressed),
          ],
        ),
      ],
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.runnerName});

  final String runnerName;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          'Olá, $runnerName.',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.headline,
        ),
        const Text('Cada quilômetro conta.', style: AppTextStyles.body),
      ],
    );
  }
}

class _RunButton extends StatelessWidget {
  const _RunButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppRadius.md);

    return Material(
      color: AppColors.accent,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onPressed,
        borderRadius: borderRadius,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              AppIcon(AppIcons.play),
              Text('Correr', style: AppTextStyles.button),
            ],
          ),
        ),
      ),
    );
  }
}
