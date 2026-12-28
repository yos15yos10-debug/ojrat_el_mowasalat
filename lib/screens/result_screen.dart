import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/currency.dart';
import '../models/stage_data.dart';
import '../services/ad_service.dart';
import '../services/app_state.dart';
import 'play_screen.dart';

class ResultScreen extends StatefulWidget {
  final AppState appState;
  final RoundResult result;
  final bool shouldShowAd;

  const ResultScreen({
    super.key,
    required this.appState,
    required this.result,
    required this.shouldShowAd,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  // On failure: 0 = smile, 1 = surprise, 2 = door man with comic speech bubble!
  int _seqStep = 0;
  bool _showFrownOverride = false;
  final List<Timer> _timers = [];

  @override
  void initState() {
    super.initState();
    if (!widget.result.isPerfect) {
      _playFailSequence();
    }
    if (widget.shouldShowAd) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final delayMs = widget.result.isPerfect ? 600 : 3100;
        await Future<void>.delayed(Duration(milliseconds: delayMs));
        if (!mounted) return;
        await AdService.maybeShowInterstitial(
          context,
          isOnlineSimulated: widget.appState.simulateOnline,
          onResetCounter: widget.appState.resetAdCounter,
        );
      });
    }
  }

  void _playFailSequence() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
    setState(() {
      _showFrownOverride = false;
      _seqStep = 0;
    });
    _timers.add(Timer(const Duration(milliseconds: 1150), () {
      if (mounted) setState(() => _seqStep = 1);
    }));
    _timers.add(Timer(const Duration(milliseconds: 2350), () {
      if (mounted) setState(() => _seqStep = 2);
    }));
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  String get _activeAsset {
    if (widget.result.isPerfect) return 'assets/images/result_laugh.jpg';
    if (_showFrownOverride) return 'assets/images/result_frown.jpg';
    return switch (_seqStep) {
      0 => 'assets/images/seq_smile.jpg',
      1 => 'assets/images/seq_surprise.jpg',
      _ => 'assets/images/seq_door_man.jpg',
    };
  }

  @override
  Widget build(BuildContext context) {
    final res = widget.result;
    final sc = res.scenario;
    final isDark = widget.appState.darkMode;
    final surface = isDark ? const Color(0xFF241E19) : Colors.white;
    final border = isDark ? const Color(0xFF4B3B2E) : const Color(0xFFE6CCA5);
    const okColor = Color(0xFF1F8A70);
    const badColor = Color(0xFFC93B2B);
    const accent = Color(0xFFE06D1F);

    final showComicBubble = !res.isPerfect && (_showFrownOverride || _seqStep == 2);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF181411) : const Color(0xFFFFF8EE),
        appBar: AppBar(
          backgroundColor: surface,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(
            res.isPerfect ? 'عاش يا بطل! 🎉' : 'نتيجة الجولة',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Reaction Visual Card with seamless crossfade transition.
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    height: 360,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: res.isPerfect ? okColor : badColor,
                        width: 2.5,
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 620),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: Image.asset(
                            _activeAsset,
                            key: ValueKey(_activeAsset),
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),
                        if (showComicBubble)
                          Positioned(
                            top: 22,
                            right: 14,
                            left: 60,
                            child: _ComicBubble(text: res.message),
                          ),
                        if (res.isPerfect)
                          Positioned(
                            bottom: 12,
                            left: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xE0145341),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: const Color(0xFF34D399),
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                '"${res.message}"',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        if (!res.isPerfect && !showComicBubble)
                          Positioned(
                            bottom: 12,
                            left: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                _seqStep == 0
                                    ? 'تمام أوي... أنا حسبتها صح 100%!'
                                    : 'استنى... هو فيه صوت عند الباب؟!',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                if (!res.isPerfect) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _playFailSequence,
                          icon: const Icon(Icons.replay, size: 16),
                          label: const Text('إعادة المشهد'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => setState(
                            () => _showFrownOverride = !_showFrownOverride,
                          ),
                          icon: const Icon(Icons.sentiment_dissatisfied, size: 16),
                          label: Text(_showFrownOverride ? 'مشهد الباب' : 'صورة العبوس'),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 12),

                // Score summary pill.
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'تفاصيل التصحيح',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            '${res.correctChecks} / ${res.totalChecks}'
                            '${res.isPerfect ? " • 100% ✓" : " • يلزم 100% للفتح"}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: res.isPerfect ? okColor : badColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _ResultRow(
                        label: 'إجمالي الأجرة (${sc.seatCount} × ${fmtAmount(sc.farePerSeat)})',
                        userValue: res.userTotal,
                        correctValue: sc.totalFare,
                        isCorrect: res.totalCorrect,
                      ),
                      ...res.handChecks.map(
                        (hc) => _ResultRow(
                          label: 'باقي يد ${hc.hand.index} (${hc.hand.billLabel} - ${fmtAmount(hc.hand.fareDue)})',
                          userValue: hc.userValue,
                          correctValue: hc.hand.expectedChange,
                          isCorrect: hc.isCorrect,
                        ),
                      ),
                      _ResultRow(
                        label: 'المُسلّم للسواق',
                        userValue: res.userDriver,
                        correctValue: sc.totalFare,
                        isCorrect: res.driverCorrect,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Action buttons.
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => PlayScreen(
                                appState: widget.appState,
                                stageNumber: sc.stageNumber,
                                isEndless: sc.isEndless,
                              ),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          res.isPerfect ? 'إعادة المرحلة' : 'حاول تاني 🔁',
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          if (res.isPerfect && !sc.isEndless && sc.stageNumber < 60) {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => PlayScreen(
                                  appState: widget.appState,
                                  stageNumber: sc.stageNumber + 1,
                                ),
                              ),
                            );
                          } else {
                            Navigator.of(context).pop();
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          res.isPerfect && !sc.isEndless && sc.stageNumber < 60
                              ? 'مرحلة ${sc.stageNumber + 1}'
                              : 'عودة للخريطة',
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ComicBubble extends StatelessWidget {
  final String text;
  const _ComicBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2B2118), width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 12, offset: Offset(0, 6)),
        ],
      ),
      child: Text(
        '"$text"',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF241911),
          fontSize: 15,
          fontWeight: FontWeight.w900,
          height: 1.3,
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final String label;
  final double? userValue;
  final double correctValue;
  final bool isCorrect;

  const _ResultRow({
    required this.label,
    required this.userValue,
    required this.correctValue,
    required this.isCorrect,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isCorrect
        ? const Color(0xFF1F8A70).withValues(alpha: 0.12)
        : const Color(0xFFC93B2B).withValues(alpha: 0.12);
    final accent = isCorrect ? const Color(0xFF1F8A70) : const Color(0xFFC93B2B);

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isCorrect ? Icons.check_circle : Icons.cancel,
            color: accent,
            size: 18,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            'كتبت: ${userValue == null ? "—" : fmtAmount(userValue!)} | الصح: ${fmtAmount(correctValue)}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}
