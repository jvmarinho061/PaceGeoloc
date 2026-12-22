import 'package:flutter_test/flutter_test.dart';
import 'package:project/core/formatters/date_formatter.dart';
import 'package:project/core/formatters/run_formatter.dart';

void main() {
  test('formata distância com vírgula e sem decimal desnecessário', () {
    expect(RunFormatter.kilometers(18.4), '18,4');
    expect(RunFormatter.kilometers(25), '25');
    expect(RunFormatter.kilometers(10.04), '10');
  });

  test('formata ritmo e duração', () {
    expect(RunFormatter.pace(const Duration(minutes: 5, seconds: 4)), '5:04');
    expect(RunFormatter.pace(null), '--');
    expect(RunFormatter.minutes(const Duration(minutes: 15)), '15');
    expect(RunFormatter.minutes(const Duration(minutes: 65)), '1h 05');
  });

  test('formata a distância da corrida sempre com duas casas', () {
    expect(RunFormatter.preciseKilometers(0), '0,00');
    expect(RunFormatter.preciseKilometers(2.481), '2,48');
    expect(RunFormatter.preciseKilometers(10), '10,00');
  });

  test('formata o cronômetro com e sem horas', () {
    expect(RunFormatter.stopwatch(Duration.zero), '00:00');
    expect(
      RunFormatter.stopwatch(const Duration(minutes: 14, seconds: 8)),
      '14:08',
    );
    expect(
      RunFormatter.stopwatch(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '1:02:03',
    );
  });

  test('formata período dentro do mês e entre meses', () {
    expect(
      DateFormatter.period(DateTime(2026, 11, 16), DateTime(2026, 11, 22)),
      '16–22 NOV',
    );
    expect(
      DateFormatter.period(DateTime(2026, 11, 30), DateTime(2026, 12, 6)),
      '30 NOV–6 DEZ',
    );
  });

  test('usa "Hoje" somente para o dia atual', () {
    final today = DateTime(2026, 11, 21);
    expect(
      DateFormatter.relativeDateTime(
        DateTime(2026, 11, 21, 7, 12),
        today: today,
      ),
      'Hoje, 07:12',
    );
    expect(
      DateFormatter.relativeDateTime(DateTime(2026, 11, 19, 18), today: today),
      '19 NOV, 18:00',
    );
  });
}
