import 'package:flutter/services.dart';

abstract final class GoalDistanceInput {
  static final _partial = RegExp(r'^\d{0,4}([.,]\d?)?$');

  static final TextInputFormatter formatter = TextInputFormatter.withFunction(
    (previous, next) => _partial.hasMatch(next.text) ? next : previous,
  );

  static double? parse(String text) {
    final value = double.tryParse(text.trim().replaceFirst(',', '.'));
    return value != null && value.isFinite && value > 0 ? value : null;
  }
}
