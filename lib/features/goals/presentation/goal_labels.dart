import '../../../core/formatters/date_formatter.dart';
import '../../../core/formatters/run_formatter.dart';
import '../../../core/widgets/app_icon.dart';
import '../domain/distance_goal.dart';
import '../domain/goal_period.dart';

extension GoalPeriodLabels on GoalPeriod {
  String get title => switch (this) {
    GoalPeriod.monthly => 'Meta mensal',
    GoalPeriod.weekly => 'Meta semanal',
    GoalPeriod.daily => 'Meta diária',
  };

  String get description => switch (this) {
    GoalPeriod.monthly => 'Planeje a distância do mês',
    GoalPeriod.weekly => 'Organize a quilometragem da semana',
    GoalPeriod.daily => 'Defina a distância do dia',
  };

  AppIcons get icon => switch (this) {
    GoalPeriod.monthly => AppIcons.target,
    GoalPeriod.weekly => AppIcons.calendar,
    GoalPeriod.daily => AppIcons.bolt,
  };

  String intervalLabel(DateTime today) {
    switch (this) {
      case GoalPeriod.monthly:
        return DateFormatter.capitalizedMonth(today);
      case GoalPeriod.weekly:
        final (:start, :end) = intervalOf(today);
        return DateFormatter.lowercasePeriod(
          start,
          DateTime(end.year, end.month, end.day - 1),
        );
      case GoalPeriod.daily:
        return 'Hoje';
    }
  }

  String summary(DistanceGoal goal, DateTime today) {
    final completed = RunFormatter.kilometers(goal.completedKm);
    final target = RunFormatter.kilometers(goal.targetKm);
    final when = switch (this) {
      GoalPeriod.monthly => 'em ${DateFormatter.month(today)}',
      GoalPeriod.weekly => 'nesta semana',
      GoalPeriod.daily => 'hoje',
    };
    return '$completed de $target km $when';
  }
}
