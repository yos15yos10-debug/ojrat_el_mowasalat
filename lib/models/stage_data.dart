import 'currency.dart';

class GameZone {
  final int id;
  final String name;
  final String badge;
  final int startStage;
  final int endStage;
  final int minSeats;
  final int maxSeats;
  final String subtitle;

  const GameZone({
    required this.id,
    required this.name,
    required this.badge,
    required this.startStage,
    required this.endStage,
    required this.minSeats,
    required this.maxSeats,
    required this.subtitle,
  });

  static const List<GameZone> all = [
    GameZone(
      id: 1,
      name: 'شارع المبتدئين',
      badge: '🌱',
      startStage: 1,
      endStage: 10,
      minSeats: 4,
      maxSeats: 5,
      subtitle: 'كراسي قليلة • أرقام صحيحة • يد بيد',
    ),
    GameZone(
      id: 2,
      name: 'موقف وسط البلد',
      badge: '🚕',
      startStage: 11,
      endStage: 20,
      minSeats: 6,
      maxSeats: 8,
      subtitle: 'دفع جماعي: "خد اتنين" أو "تلاتة"',
    ),
    GameZone(
      id: 3,
      name: 'طريق الدائري',
      badge: '🛣️',
      startStage: 21,
      endStage: 30,
      minSeats: 8,
      maxSeats: 10,
      subtitle: 'تداخل الأيادي وسط الزحمة',
    ),
    GameZone(
      id: 4,
      name: 'محطة الفكة',
      badge: '🪙',
      startStage: 31,
      endStage: 40,
      minSeats: 10,
      maxSeats: 12,
      subtitle: 'كسور وأنصاص في الأجرة',
    ),
    GameZone(
      id: 5,
      name: 'ساعة الذروة',
      badge: '🔥',
      startStage: 41,
      endStage: 50,
      minSeats: 12,
      maxSeats: 14,
      subtitle: 'أوراق متفرقة + مفاجأة ورقة ضخمة!',
    ),
    GameZone(
      id: 6,
      name: 'أسطورة الكرسي الأمامي',
      badge: '👑',
      startStage: 51,
      endStage: 60,
      minSeats: 14,
      maxSeats: 14,
      subtitle: 'كل التعقيدات + عدّاد صبر الركاب',
    ),
  ];

  static GameZone forStage(int stage) {
    final clamped = stage.clamp(1, 60);
    return all.firstWhere((z) => clamped >= z.startStage && clamped <= z.endStage);
  }
}

enum HandStage { hidden, showingMoney, waitingChange, handedBack }

class HandPayment {
  final int index;
  final String groupLabel;
  final int seatCount;
  final double fareDue;
  final double paidAmount;
  final String billLabel;
  final double expectedChange;
  final bool isLeftSide;
  final bool isHugeBill;
  final bool isSplitBills;
  final double verticalFraction;
  final int appearDelayMs;

  HandStage stage;
  String userChangeText;

  HandPayment({
    required this.index,
    required this.groupLabel,
    required this.seatCount,
    required this.fareDue,
    required this.paidAmount,
    required this.billLabel,
    required this.expectedChange,
    required this.isLeftSide,
    required this.isHugeBill,
    required this.isSplitBills,
    required this.verticalFraction,
    required this.appearDelayMs,
    this.stage = HandStage.hidden,
    this.userChangeText = '',
  });
}

class RoundScenario {
  final int stageNumber;
  final bool isEndless;
  final GameZone zone;
  final ArabCurrency currency;
  final double farePerSeat;
  final int seatCount;
  final double totalFare;
  final List<HandPayment> hands;
  final bool hasPatienceTimer;
  final int timerSeconds;
  final String? packTitle;

  RoundScenario({
    required this.stageNumber,
    required this.isEndless,
    required this.zone,
    required this.currency,
    required this.farePerSeat,
    required this.seatCount,
    required this.totalFare,
    required this.hands,
    required this.hasPatienceTimer,
    required this.timerSeconds,
    this.packTitle,
  });
}

enum ErrorCategory { perfect, minor, big, negative, shortDriver, hugeFail, timedOut }

class HandCheckResult {
  final HandPayment hand;
  final double? userValue;
  final bool isCorrect;

  const HandCheckResult({
    required this.hand,
    required this.userValue,
    required this.isCorrect,
  });
}

class RoundResult {
  final RoundScenario scenario;
  final double? userTotal;
  final double? userDriver;
  final bool totalCorrect;
  final bool driverCorrect;
  final List<HandCheckResult> handChecks;
  final bool timedOut;
  final bool isPerfect;
  final ErrorCategory category;
  final String message;

  const RoundResult({
    required this.scenario,
    required this.userTotal,
    required this.userDriver,
    required this.totalCorrect,
    required this.driverCorrect,
    required this.handChecks,
    required this.timedOut,
    required this.isPerfect,
    required this.category,
    required this.message,
  });

  int get totalChecks => 2 + handChecks.length;
  int get correctChecks {
    var count = 0;
    if (totalCorrect) count++;
    if (driverCorrect) count++;
    for (final h in handChecks) {
      if (h.isCorrect) count++;
    }
    return count;
  }
}
