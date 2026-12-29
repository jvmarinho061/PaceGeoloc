import 'package:flutter/widgets.dart';

import '../../../../core/formatters/date_formatter.dart';
import '../../../../core/formatters/run_formatter.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/run.dart';

class LastRunSection extends StatelessWidget {
  const LastRunSection({super.key, required this.run, required this.today});

  final Run run;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 9,
      children: [
        const SectionHeader(title: 'Última corrida'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            spacing: 10,
            children: [
              const IconBadge(icon: AppIcons.route, padding: 8, radius: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(run.title, style: AppTextStyles.itemTitle),
                    Text(
                      DateFormatter.relativeDateTime(
                        run.startedAt,
                        today: today,
                      ),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 1,
                children: [
                  Text(
                    '${RunFormatter.kilometers(run.distanceKm)} km',
                    style: AppTextStyles.itemTitle,
                  ),
                  Text(
                    run.averagePace == null
                        ? '--'
                        : '${RunFormatter.pace(run.averagePace)} /km',
                    style: AppTextStyles.caption,
                  ),
                  Text(
                    '${RunFormatter.minutes(run.duration)} min',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
              const AppIcon(AppIcons.chevronRight),
            ],
          ),
        ),
      ],
    );
  }
}
