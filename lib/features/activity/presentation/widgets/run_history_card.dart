import 'package:flutter/widgets.dart';

import '../../../../core/formatters/date_formatter.dart';
import '../../../../core/formatters/run_formatter.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../../home/domain/run.dart';

class RunHistoryCard extends StatelessWidget {
  const RunHistoryCard({super.key, required this.run, required this.today});

  final Run run;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 74),
        child: AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            spacing: 10,
            children: [
              const IconBadge(icon: AppIcons.route, padding: 8, radius: 11),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(run.title, style: AppTextStyles.itemTitle),
                    Text(
                      DateFormatter.dayAndTime(run.startedAt, today: today),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 1,
                children: [
                  Text(
                    '${RunFormatter.kilometers(run.distanceKm)} km',
                    style: AppTextStyles.itemTitle,
                  ),
                  Text(
                    RunFormatter.duration(run.duration),
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
