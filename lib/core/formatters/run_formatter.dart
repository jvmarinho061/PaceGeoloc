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

  static String stopwatch(Duration duration) {
    final seconds = _twoDigits(duration.inSeconds % 60);
    if (duration.inHours == 0) {
      return '${_twoDigits(duration.inMinutes)}:$seconds';
    }
    return '${duration.inHours}:${_twoDigits(duration.inMinutes % 60)}:$seconds';
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
