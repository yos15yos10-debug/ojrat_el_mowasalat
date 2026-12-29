import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/currency.dart';
import '../models/stage_data.dart';
import '../services/app_state.dart';
import '../services/round_generator.dart';
import 'result_screen.dart';

class PlayScreen extends StatefulWidget {
  final AppState appState;
  final int stageNumber;
  final bool isEndless;

  const PlayScreen({
    super.key,
    required this.appState,
    required this.stageNumber,
    this.isEndless = false,
  });

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  late RoundScenario _scenario;
  final _totalCtrl = TextEditingController();
  final _driverCtrl = TextEditingController();
  final Map<int, TextEditingController> _handCtrls = {};
  final List<Timer> _handTimers = [];
  Timer? _patienceTimer;
  double _patience = 1.0;
  bool _hugeToastVisible = false;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _scenario = RoundGenerator.generate(
      stageNumber: widget.stageNumber,
      currency: widget.appState.currency,
      isEndless: widget.isEndless,
    );
    for (final h in _scenario.hands) {
      _handCtrls[h.index] = TextEditingController();
      _handTimers.add(
        Timer(Duration(milliseconds: h.appearDelayMs), () {
          if (!mounted || _submitted) return;
          setState(() {
            if (h.stage == HandStage.hidden) {
              h.stage = HandStage.showingMoney;
            }
            if (h.isHugeBill) {
              _hugeToastVisible = true;
              if (widget.appState.soundEnabled) {
                HapticFeedback.heavyImpact();
              }
              Timer(const Duration(milliseconds: 2400), () {
                if (mounted) setState(() => _hugeToastVisible = false);
              });
            } else if (widget.appState.soundEnabled) {
              HapticFeedback.lightImpact();
            }
          });
        }),
      );
    }

    if (_scenario.hasPatienceTimer) {
      final totalMs = _scenario.timerSeconds * 1000;
      const tickMs = 250;
      var elapsed = 0;
      _patienceTimer = Timer.periodic(const Duration(milliseconds: tickMs), (t) {
        if (!mounted || _submitted) {
          t.cancel();
          return;
        }
        elapsed += tickMs;
        setState(() {
          _patience = (1.0 - elapsed / totalMs).clamp(0.0, 1.0);
        });
        if (_patience <= 0) {
          t.cancel();
          _submit(timedOut: true);
        }
      });
    }
  }

  @override
  void dispose() {
    for (final t in _handTimers) {
      t.cancel();
    }
    _patienceTimer?.cancel();
    _totalCtrl.dispose();
    _driverCtrl.dispose();
    for (final c in _handCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _takeMoney(HandPayment hand) {
    if (hand.stage != HandStage.showingMoney) return;
    if (widget.appState.soundEnabled) HapticFeedback.selectionClick();
    setState(() => hand.stage = HandStage.waitingChange);
  }

  void _handBackChange(HandPayment hand) {
    hand.userChangeText = _handCtrls[hand.index]?.text ?? '';
    if (widget.appState.soundEnabled) HapticFeedback.lightImpact();
    setState(() => hand.stage = HandStage.handedBack);
  }

  Future<void> _submit({bool timedOut = false}) async {
    if (_submitted) return;
    _submitted = true;
    for (final t in _handTimers) {
      t.cancel();
    }
    _patienceTimer?.cancel();

    for (final h in _scenario.hands) {
      h.userChangeText = _handCtrls[h.index]?.text ?? '';
    }

    final result = RoundGenerator.evaluate(
      scenario: _scenario,
      rawTotal: _totalCtrl.text,
      rawDriver: _driverCtrl.text,
      timedOut: timedOut,
    );

    final shouldShowAd = await widget.appState.recordRoundFinished(
      stageNumber: _scenario.stageNumber,
      isPerfect: result.isPerfect,
      isEndless: _scenario.isEndless,
    );

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          appState: widget.appState,
          result: result,
          shouldShowAd: shouldShowAd,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.appState.darkMode;
    final surface = isDark ? const Color(0xFF241E19) : Colors.white;
    final surface2 = isDark ? const Color(0xFF302720) : const Color(0xFFFEF1DC);
    final border = isDark ? const Color(0xFF4B3B2E) : const Color(0xFFE6CCA5);
    const accent = Color(0xFFE06D1F);
    const okColor = Color(0xFF1F8A70);

    final allHandsDone = _scenario.hands.every((h) => h.stage == HandStage.handedBack);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF181411) : const Color(0xFFFFF8EE),
        appBar: AppBar(
          backgroundColor: surface,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _scenario.isEndless
                    ? 'المشوار اللانهائي ∞'
                    : 'مرحلة ${_scenario.stageNumber}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              Text(
                '${_scenario.zone.badge} ${_scenario.zone.name}',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? const Color(0xFFBFA994) : const Color(0xFF755E4A),
                ),
              ),
            ],
          ),
          actions: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: surface2,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: Center(
                child: Text(
                  '${_scenario.seatCount} كراسي',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(left: 10, right: 2, top: 10, bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  'الفرد ${fmtAmount(_scenario.farePerSeat)} ${_scenario.currency.unit}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (_scenario.hasPatienceTimer)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _patience > 0.55
                                ? 'صبر الركاب: رايقين'
                                : _patience > 0.25
                                    ? 'صبر الركاب: يلا يا أسطى!'
                                    : 'صبر الركاب: هيقوموا عليّك!',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${(_patience * _scenario.timerSeconds).ceil()}ث',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          minHeight: 7,
                          value: _patience,
                          backgroundColor: surface2,
                          valueColor: AlwaysStoppedAnimation(
                            _patience > 0.5
                                ? okColor
                                : _patience > 0.25
                                    ? const Color(0xFFD4891A)
                                    : const Color(0xFFC93B2B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final h = constraints.maxHeight;
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: border, width: 2.5),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                'assets/images/bg_microbus_play.jpg',
                                fit: BoxFit.cover,
                                alignment: Alignment.center,errorBuilder: (context, error, stack) => Center(child: Text('$error')),
                              ),
                              Positioned(
                                top: 10,
                                left: 10,
                                right: 10,
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: allHandsDone
                                          ? okColor.withValues(alpha: 0.92)
                                          : Colors.black.withValues(alpha: 0.62),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      allHandsDone
                                          ? 'خلصت كل الأيادي — سلّم الحساب بالأسفل'
                                          : 'المس اليد لاستلام الفلوس',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (_hugeToastVisible)
                                Positioned(
                                  top: 46,
                                  left: 16,
                                  right: 16,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD97706),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Text(
                                      '⚠️ مفاجأة! ورقة كبيرة وسط الزحمة!',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              ..._scenario.hands.map((hand) {
                                final isVisible = hand.stage == HandStage.showingMoney ||
                                    hand.stage == HandStage.waitingChange;
                                final handWidth = w * 0.56;
                                final offLeft = hand.isLeftSide ? -handWidth - 20 : w + 20;
                                final targetLeft = hand.isLeftSide ? -8.0 : w - handWidth + 8.0;
                                final topPos = (h * hand.verticalFraction).clamp(48.0, h - 140.0);

                                return AnimatedPositioned(
                                  duration: const Duration(milliseconds: 440),
                                  curve: Curves.easeOutCubic,
                                  left: isVisible ? targetLeft : offLeft,
                                  top: topPos,
                                  width: handWidth,
                                  child: AnimatedOpacity(
                                    duration: const Duration(milliseconds: 280),
                                    opacity: isVisible ? 1.0 : 0.0,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: hand.isLeftSide
                                          ? CrossAxisAlignment.end
                                          : CrossAxisAlignment.start,
                                      children: [
                                        if (hand.stage == HandStage.showingMoney)
                                          _MoneyBadge(
                                            hand: hand,
                                            unit: _scenario.currency.unit,
                                          )
                                        else if (hand.stage == HandStage.waitingChange)
                                          _ChangeBubble(
                                            controller: _handCtrls[hand.index]!,
                                            onConfirm: () => _handBackChange(hand),
                                          ),
                                        const SizedBox(height: 4),
                                        GestureDetector(
                                          onTap: () => _takeMoney(hand),
                                          child: Transform.flip(
                                            flipX: !hand.isLeftSide,
                                            child: Image.asset(
                                              hand.stage == HandStage.waitingChange
                                                  ? 'assets/images/hand_wait_change.png'
                                                  : 'assets/images/hand_give_money.png',
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                decoration: BoxDecoration(
                  color: surface,
                  border: Border(top: BorderSide(color: border)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _PlainNumberField(
                            label: 'إجمالي الأجرة',
                            controller: _totalCtrl,
                            surface2: surface2,
                            border: border,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _PlainNumberField(
                            label: 'المُسلّم للسواق',
                            controller: _driverCtrl,
                            surface2: surface2,
                            border: border,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => _submit(timedOut: false),
                        style: FilledButton.styleFrom(
                          backgroundColor: okColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'سلّم الفلوس وحاسبني!',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoneyBadge extends StatelessWidget {
  final HandPayment hand;
  final String unit;

  const _MoneyBadge({required this.hand, required this.unit});

  @override
  Widget build(BuildContext context) {
    final bg = hand.isHugeBill ? const Color(0xFFFFF2CC) : const Color(0xFFE9F8EF);
    final border = hand.isHugeBill ? const Color(0xFFD97706) : const Color(0xFF1F8A70);
    final textCol = hand.isHugeBill ? const Color(0xFF8A3D00) : const Color(0xFF104F3D);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 2.2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        '${fmtAmount(hand.paidAmount)} $unit',
        style: TextStyle(
          color: textCol,
          fontSize: 13,
          fontWeight: FontWeight.w900,
        ),
      ),
      );
  }
}

class _ChangeBubble extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onConfirm;

  const _ChangeBubble({required this.controller, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE06D1F), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 72,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                isDense: true,
                hintText: 'الباقي',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              ),
            ),
          ),
          IconButton(
            onPressed: onConfirm,
            icon: const Icon(Icons.check_circle, color: Color(0xFF1F8A70)),
          ),
        ],
      ),
    );
  }
}
class _PlainNumberField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Color surface2;
  final Color border;

  const _PlainNumberField({
    required this.label,
    required this.controller,
    required this.surface2,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: surface2,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
