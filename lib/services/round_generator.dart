import 'dart:math';
import '../data/sarcasm_bank.dart';
import '../models/currency.dart';
import '../models/stage_data.dart';

class RoundGenerator {
  static final _rng = Random();

  static RoundScenario generate({
    required int stageNumber,
    required ArabCurrency currency,
    bool isEndless = false,
  }) {
    final effectiveStage = isEndless ? 60 : stageNumber.clamp(1, 60);
    final zone = GameZone.forStage(effectiveStage);

    final intFares =
        currency.baseFares.where((f) => f == f.roundToDouble()).toList();
    final fracFares =
        currency.baseFares.where((f) => f != f.roundToDouble()).toList();

    final useFraction = zone.id >= 4 &&
        fracFares.isNotEmpty &&
        (zone.id >= 5 || _rng.nextDouble() > 0.35);
    final farePool = useFraction
        ? fracFares
        : (intFares.isNotEmpty ? intFares : currency.baseFares);
    final fare = farePool[_rng.nextInt(farePool.length)];

    final seatSpan = zone.maxSeats - zone.minSeats;
    final seatCount = zone.minSeats + (seatSpan > 0 ? _rng.nextInt(seatSpan + 1) : 0);
    final totalFare = ((seatCount * fare) * 100).round() / 100;

    final maxHands = zone.id == 1 ? 3 : (zone.id <= 3 ? 4 : 5);
    var remaining = seatCount;
    final hands = <HandPayment>[];
    final slots = [0.29, 0.42, 0.55, 0.67, 0.35];

    var idx = 0;
    while (remaining > 0) {
      idx++;
      final slotsLeft = maxHands - hands.length;
      int groupSize;
      if (slotsLeft <= 1) {
        groupSize = remaining;
      } else if (zone.id >= 2 && remaining >= 2 && _rng.nextDouble() > 0.35) {
        groupSize = min(remaining, 2 + _rng.nextInt(2));
      } else {
        groupSize = min(remaining, max(1, (remaining / slotsLeft).ceil()));
      }
      remaining -= groupSize;

      final due = ((groupSize * fare) * 100).round() / 100;
      var paid = _pickBill(currency, due, zone.id);
      var isSplit = false;
      var billLabel = fmtAmount(paid);

      if (zone.id >= 5 && paid > currency.bills.first && _rng.nextDouble() > 0.6) {
        final halfA = (due / 2).ceilToDouble();
        final halfB = paid - halfA;
        if (halfA > 0 && halfB > 0) {
          isSplit = true;
          billLabel = '${fmtAmount(halfA)} + ${fmtAmount(halfB)}';
        }
      }

      final change = ((paid - due) * 100).round() / 100;
      final isLeft = idx.isOdd;
      final delay = zone.id >= 3 ? 280 + (idx - 1) * 340 : 300 + (idx - 1) * 580;

      hands.add(
        HandPayment(
          index: idx,
          groupLabel: groupSize > 1 ? 'خد $groupSize' : 'فرد',
          seatCount: groupSize,
          fareDue: due,
          paidAmount: paid,
          billLabel: billLabel,
          expectedChange: change,
          isLeftSide: isLeft,
          isHugeBill: false,
          isSplitBills: isSplit,
          verticalFraction: slots[(idx - 1) % slots.length],
          appearDelayMs: delay,
        ),
      );
    }

    // Surprise huge bill in Zone 5, Zone 6, and Endless mode.
    if (zone.id >= 5 && hands.length >= 2) {
      final last = hands.last;
      final hugeCandidates =
          currency.hugeBills.where((b) => b > last.fareDue * 1.6).toList();
      final hugeVal = hugeCandidates.isNotEmpty
          ? hugeCandidates[_rng.nextInt(hugeCandidates.length)]
          : currency.hugeBills.reduce(max);
      if (hugeVal > last.fareDue) {
        final change = ((hugeVal - last.fareDue) * 100).round() / 100;
        hands[hands.length - 1] = HandPayment(
          index: last.index,
          groupLabel: last.groupLabel,
          seatCount: last.seatCount,
          fareDue: last.fareDue,
          paidAmount: hugeVal,
          billLabel: fmtAmount(hugeVal),
          expectedChange: change,
          isLeftSide: last.isLeftSide,
          isHugeBill: true,
          isSplitBills: false,
          verticalFraction: last.verticalFraction,
          appearDelayMs: 1700 + (hands.length - 1) * 260,
        );
      }
    }

    return RoundScenario(
      stageNumber: effectiveStage,
      isEndless: isEndless,
      zone: zone,
      currency: currency,
      farePerSeat: fare,
      seatCount: seatCount,
      totalFare: totalFare,
      hands: hands,
      hasPatienceTimer: zone.id >= 6 || isEndless,
      timerSeconds: isEndless ? 55 : 65,
    );
  }

  static double _pickBill(ArabCurrency currency, double due, int zoneId) {
    final valid = currency.bills.where((b) => b > due).toList();
    if (valid.isNotEmpty) {
      final pool = zoneId <= 2 ? valid.take(2).toList() : valid;
      return pool[_rng.nextInt(pool.length)];
    }
    final step = currency.bills.last;
    final up = (due / step).ceil() * step;
    return up > due ? up : up + step;
  }

  static bool _approxEqual(double? a, double b) =>
      a != null && (a - b).abs() < 0.005;

  static RoundResult evaluate({
    required RoundScenario scenario,
    required String rawTotal,
    required String rawDriver,
    required bool timedOut,
  }) {
    final userTotal = parseUserNumber(rawTotal);
    final userDriver = parseUserNumber(rawDriver);
    final totalOk = _approxEqual(userTotal, scenario.totalFare);
    final driverOk = _approxEqual(userDriver, scenario.totalFare);

    var anyNegative = (userTotal != null && userTotal < 0) ||
        (userDriver != null && userDriver < 0);
    var hugeFailed = false;
    var bigDiff = !totalOk &&
        (userTotal == null || (userTotal - scenario.totalFare).abs() >= scenario.farePerSeat);
    final shortDriver = userDriver == null || userDriver < scenario.totalFare;

    final checks = <HandCheckResult>[];
    for (final hand in scenario.hands) {
      final u = parseUserNumber(hand.userChangeText);
      final ok = _approxEqual(u, hand.expectedChange);
      if (u != null && u < 0) anyNegative = true;
      if (hand.isHugeBill && !ok) hugeFailed = true;
      if (!ok && u != null && (u - hand.expectedChange).abs() >= scenario.farePerSeat) {
        bigDiff = true;
      }
      checks.add(HandCheckResult(hand: hand, userValue: u, isCorrect: ok));
    }

    final allHandsOk = checks.every((c) => c.isCorrect);
    final isPerfect = !timedOut && totalOk && driverOk && allHandsOk;

    final ErrorCategory category;
    if (isPerfect) {
      category = ErrorCategory.perfect;
    } else if (timedOut) {
      category = ErrorCategory.timedOut;
    } else if (anyNegative) {
      category = ErrorCategory.negative;
    } else if (shortDriver && userDriver != null && userDriver < scenario.totalFare * 0.6) {
      category = ErrorCategory.shortDriver;
    } else if (hugeFailed) {
      category = ErrorCategory.hugeFail;
    } else if (bigDiff || !driverOk) {
      category = ErrorCategory.big;
    } else {
      category = ErrorCategory.minor;
    }

    final highlightedHand = scenario.hands.firstWhere(
      (h) => h.isHugeBill,
      orElse: () => scenario.hands.reduce(
        (a, b) => b.paidAmount > a.paidAmount ? b : a,
      ),
    );

    final message = SarcasmBank.pickFor(
      category,
      currency: scenario.currency,
      highlightedHand: highlightedHand,
    );

    return RoundResult(
      scenario: scenario,
      userTotal: userTotal,
      userDriver: userDriver,
      totalCorrect: totalOk,
      driverCorrect: driverOk,
      handChecks: checks,
      timedOut: timedOut,
      isPerfect: isPerfect,
      category: category,
      message: message,
    );
  }
}
