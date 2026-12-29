class Run {
  const Run({
    required this.title,
    required this.startedAt,
    required this.distanceKm,
    required this.duration,
    this.averagePace,
  });

  final String title;
  final DateTime startedAt;
  final double distanceKm;
  final Duration duration;

  final Duration? averagePace;
}
