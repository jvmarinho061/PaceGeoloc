typedef DateInterval = ({DateTime start, DateTime end});

enum GoalPeriod {
  monthly,
  weekly,
  daily;

  DateInterval intervalOf(DateTime today) {
    final DateTime(:year, :month, :day, :weekday) = today;
    switch (this) {
      case GoalPeriod.monthly:
        return (start: DateTime(year, month), end: DateTime(year, month + 1));
      case GoalPeriod.weekly:
        // Semana de segunda a domingo.
        final monday = day - (weekday - DateTime.monday);
        return (
          start: DateTime(year, month, monday),
          end: DateTime(year, month, monday + DateTime.daysPerWeek),
        );
      case GoalPeriod.daily:
        return (
          start: DateTime(year, month, day),
          end: DateTime(year, month, day + 1),
        );
    }
  }
}
