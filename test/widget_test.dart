import 'package:flutter_test/flutter_test.dart';
import 'package:ojrat_el_mowasalat/models/currency.dart';
import 'package:ojrat_el_mowasalat/models/stage_data.dart';
import 'package:ojrat_el_mowasalat/services/round_generator.dart';

void main() {
  test('All 6 zones cover stages 1 through 60', () {
    for (var s = 1; s <= 60; s++) {
      final zone = GameZone.forStage(s);
      expect(s >= zone.startStage && s <= zone.endStage, isTrue);
    }
  });

  test('RoundGenerator sums hand seats accurately and grades 100% perfect', () {
    final egp = ArabCurrency.byId('egp');
    final scenario = RoundGenerator.generate(stageNumber: 12, currency: egp);

    final seatSum = scenario.hands.fold<int>(0, (acc, h) => acc + h.seatCount);
    expect(seatSum, scenario.seatCount);

    for (final h in scenario.hands) {
      h.userChangeText = fmtAmount(h.expectedChange);
    }

    final result = RoundGenerator.evaluate(
      scenario: scenario,
      rawTotal: fmtAmount(scenario.totalFare),
      rawDriver: fmtAmount(scenario.totalFare),
      timedOut: false,
    );
    expect(result.isPerfect, isTrue);
    expect(result.category, ErrorCategory.perfect);
  });

  test('Negative change triggers negative sarcasm category', () {
    final egp = ArabCurrency.byId('egp');
    final scenario = RoundGenerator.generate(stageNumber: 5, currency: egp);
    scenario.hands.first.userChangeText = '-5';
    final result = RoundGenerator.evaluate(
      scenario: scenario,
      rawTotal: fmtAmount(scenario.totalFare),
      rawDriver: fmtAmount(scenario.totalFare),
      timedOut: false,
    );
    expect(result.isPerfect, isFalse);
    expect(result.category, ErrorCategory.negative);
  });

  test('parseUserNumber handles Arabic digits and decimal comma', () {
    expect(parseUserNumber('١٢،٥'), 12.5);
    expect(parseUserNumber('50'), 50.0);
  });
}
