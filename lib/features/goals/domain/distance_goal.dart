class DistanceGoal {
  const DistanceGoal({required this.completedKm, required this.targetKm})
    : assert(targetKm > 0, 'A meta precisa ser maior que zero.');

  static const maxTargetKm = 10000;

  final double completedKm;
  final double targetKm;

  double get progress => completedKm / targetKm;
}
