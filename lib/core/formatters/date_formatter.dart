abstract final class DateFormatter {
  static const _weekdays = ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM'];
  static const _months = [
    'janeiro',
    'fevereiro',
    'março',
    'abril',
    'maio',
    'junho',
    'julho',
    'agosto',
    'setembro',
    'outubro',
    'novembro',
    'dezembro',
  ];

  /// Recebe o dia no padrão de [DateTime.weekday]: 1 (segunda) a 7 (domingo).
  static String weekday(int weekday) => _weekdays[weekday - 1];

  static String month(DateTime date) => _months[date.month - 1];

  /// Ex.: `Novembro`.
  static String capitalizedMonth(DateTime date) {
    final name = month(date);
    return '${name[0].toUpperCase()}${name.substring(1)}';
  }

  /// Ex.: `SÁB, 21 NOV`.
  static String shortDate(DateTime date) =>
      '${weekday(date.weekday)}, ${_dayAndMonth(date)}';

  /// Ex.: `16–22 NOV` ou `30 NOV–6 DEZ`.
  static String period(DateTime start, DateTime end) =>
      _range(start, end, _dayAndMonth);

  /// Como [period], com o mês em minúsculas. Ex.: `16–22 nov`.
  static String lowercasePeriod(DateTime start, DateTime end) =>
      _range(start, end, (date) => _dayAndMonth(date).toLowerCase());

  static String _range(
    DateTime start,
    DateTime end,
    String Function(DateTime) label,
  ) {
    final startLabel = start.month == end.month ? '${start.day}' : label(start);
    return '$startLabel–${label(end)}';
  }

  static String relativeDateTime(DateTime date, {required DateTime today}) {
    final isToday =
        date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
    return '${isToday ? 'Hoje' : _dayAndMonth(date)}, ${_time(date)}';
  }

  /// Ex.: `21 nov · 07:12`; com o ano quando não é o de [today].
  static String dayAndTime(DateTime date, {required DateTime today}) {
    final year = date.year == today.year ? '' : ' ${date.year}';
    return '${_dayAndMonth(date).toLowerCase()}$year · ${_time(date)}';
  }

  static String _time(DateTime date) =>
      '${_twoDigits(date.hour)}:${_twoDigits(date.minute)}';

  static String _dayAndMonth(DateTime date) =>
      '${date.day} ${month(date).substring(0, 3).toUpperCase()}';

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
