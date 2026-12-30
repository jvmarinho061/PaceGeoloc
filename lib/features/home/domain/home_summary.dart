import 'run.dart';
import 'weekly_progress.dart';

class HomeSummary {
  const HomeSummary({required this.today, required this.week, this.lastRun});

  final DateTime today;
  final WeeklyProgress week;
  final Run? lastRun;
}
