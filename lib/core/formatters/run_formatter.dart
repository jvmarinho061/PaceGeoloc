abstract final class RunFormatter {
  static String kilometers(double value) =>
      value.toStringAsFixed(1).replaceFirst('.0', '').replaceFirst('.', ',');

  static String preciseKilometers(double value) =>
      value.toStringAsFixed(2).replaceFirst('.', ',');

  static String percentage(double fraction) => '${(fraction * 100).round()}%';

  static String pace(Duration? pace) {
    if (pace == null) return '--';
    return '${pace.inMinutes}:${_twoDigits(pace.inSeconds % 60)}';
  }

  static String minutes(Duration duration) {
    if (duration.inHours == 0) return '${duration.inMinutes}';
    return '${duration.inHours}h ${_twoDigits(duration.inMinutes % 60)}';
  }

  /// Ex.: `15 min`, `34 min 10 s` ou `1h 05 min`. Partes zeradas no fim
  /// ficam de fora.
  static String duration(Duration duration) {
    final seconds = duration.inSeconds % 60;
    if (duration.inMinutes == 0 && seconds > 0) return '$seconds s';

    final label = '${minutes(duration)} min';
    return seconds == 0 ? label : '$label ${_twoDigits(seconds)} s';
  }

  /// Como [duration], arredondado para o minuto mais próximo.
  static String totalDuration(Duration total) =>
      duration(Duration(minutes: (total.inSeconds / 60).round()));

  static String stopwatch(Duration duration) {
    final seconds = _twoDigits(duration.inSeconds % 60);
    if (duration.inHours == 0) {
      return '${_twoDigits(duration.inMinutes)}:$seconds';
    }
    return '${duration.inHours}:${_twoDigits(duration.inMinutes % 60)}:$seconds';
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
