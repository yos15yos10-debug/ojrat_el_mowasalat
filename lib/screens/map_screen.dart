import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../data/sarcasm_bank.dart';
import '../models/stage_data.dart';
import '../services/ad_service.dart';
import '../services/app_state.dart';
import 'play_screen.dart';

class MapScreen extends StatefulWidget {
  final AppState appState;
  const MapScreen({super.key, required this.appState});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _infCtrl;

  @override
  void initState() {
    super.initState();
    _infCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _infCtrl.dispose();
    super.dispose();
  }

  void _openStage(int stage, {bool endless = false}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlayScreen(
          appState: widget.appState,
          stageNumber: stage,
          isEndless: endless,
        ),
      ),
    );
  }

  void _showStage60Dialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text(
            '🫡 ∞',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 36),
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                SarcasmBank.stage60VictoryMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFE06D1F),
                ),
              ),
              SizedBox(height: 10),
              Text(
                'تم إكمال الـ 60 مرحلة بالكامل! اتكسر الطريق والتفت الخريطة حول نفسها لتفتحلك المشوار اللانهائي ∞.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFE06D1F),
              ),
              child: const Text('شوف الطريق ∞'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    if (s.justUnlockedInfinity) {
      s.consumeInfinityFlag();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showStage60Dialog();
      });
    }

    final isDark = s.darkMode;
    final surface = isDark ? const Color(0xFF241E19) : Colors.white;
    final surface2 = isDark ? const Color(0xFF302720) : const Color(0xFFFEF1DC);
    final border = isDark ? const Color(0xFF4B3B2E) : const Color(0xFFE6CCA5);
    const accent = Color(0xFFE06D1F);
    const okColor = Color(0xFF1F8A70);

    final activeZone = GameZone.all.firstWhere(
      (z) => z.id == s.activeZoneId,
      orElse: () => GameZone.all.first,
    );
    final doneCount = s.completed60 ? 60 : (s.unlockedUpTo - 1).clamp(0, 60);
    final progress = doneCount / 60.0;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Progress Card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'رحلة الـ 60 مرحلة',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            '$doneCount / 60',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          minHeight: 10,
                          value: progress,
                          backgroundColor: surface2,
                          valueColor: const AlwaysStoppedAnimation(okColor),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'شرط فتح المرحلة التالية: حل 100% من الإجابات بدون خطأ.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 6 Zones Horizontal Strip
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: GameZone.all.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (_, i) {
                      final z = GameZone.all[i];
                      final selected = z.id == activeZone.id;
                      return ChoiceChip(
                        label: Text(
                          '${z.badge} منطقة ${z.id}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: selected ? Colors.white : null,
                          ),
                        ),
                        selected: selected,
                        selectedColor: accent,
                        backgroundColor: surface,
                        onSelected: (_) => s.setActiveZone(z.id),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 10),

                // Stages Grid (10 stages per zone)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${activeZone.badge} ${activeZone.name}',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  activeZone.subtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? const Color(0xFFBFA994)
                                        : const Color(0xFF755E4A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: surface2,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: border),
                            ),
                            child: Text(
                              activeZone.minSeats == activeZone.maxSeats
                                  ? '${activeZone.maxSeats} كرسي'
                                  : '${activeZone.minSeats}–${activeZone.maxSeats} كرسي',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 10,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 0.92,
                        ),
                        itemBuilder: (_, idx) {
                          final stageNum = activeZone.startStage + idx;
                          final isDone = s.completed60 || stageNum < s.unlockedUpTo;
                          final isCurrent =
                              !s.completed60 && stageNum == s.unlockedUpTo;
                          final isLocked = !isDone && !isCurrent;

                          return InkWell(
                            onTap: isLocked ? null : () => _openStage(stageNum),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isDone
                                    ? okColor
                                    : isCurrent
                                        ? accent
                                        : surface2,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isCurrent
                                      ? Colors.amber.shade200
                                      : border,
                                  width: isCurrent ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$stageNum',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: isLocked
                                          ? (isDark
                                              ? Colors.white54
                                              : Colors.black45)
                                          : Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Icon(
                                    isDone
                                        ? Icons.check_circle
                                        : isCurrent
                                            ? Icons.play_arrow_rounded
                                            : Icons.lock_rounded,
                                    size: 16,
                                    color: isLocked
                                        ? (isDark
                                            ? Colors.white38
                                            : Colors.black38)
                                        : Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Cracked Road & Animated Infinity Loop after Stage 60!
                if (s.completed60)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [const Color(0xFF2D221A), const Color(0xFF202A26)]
                            : [const Color(0xFFFEF1DC), const Color(0xFFE6F6F1)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: accent, width: 2.2),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          SarcasmBank.stage60VictoryMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: accent,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 110,
                          width: double.infinity,
                          child: AnimatedBuilder(
                            animation: _infCtrl,
                            builder: (_, _) => CustomPaint(
                              painter: _InfinityRoadPainter(_infCtrl.value),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () => _openStage(60, endless: true),
                            style: FilledButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'انطلق في المشوار اللانهائي ∞',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: surface2,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'المشوار اللانهائي ∞ مقفل — اجتز الـ 60 مرحلة بالكامل لفتحه',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'أكمل الـ 60 مرحلة بدون أخطاء لفتح المشوار اللانهائي ∞ (تقدّمك: $doneCount / 60)',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.lock_rounded, size: 16),
                          label: const Text('مقفل ∞'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Map-ONLY AdMob Banner (as requested!).
        MapAdBanner(isOnline: s.simulateOnline, isDark: isDark),
      ],
    );
  }
}

class _InfinityRoadPainter extends CustomPainter {
  final double progress;
  _InfinityRoadPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rx = math.min(size.width * 0.34, 120.0);
    final ry = size.height * 0.36;

    // Broken road segments on left & right edges.
    final brokenPaint = Paint()
      ..color = const Color(0xFF6B5C4D).withValues(alpha: 0.45)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(8, cy - 6), Offset(cx - rx - 18, cy + 4), brokenPaint);
    canvas.drawLine(Offset(cx + rx + 18, cy - 4), Offset(size.width - 8, cy + 6), brokenPaint);

    // Cracks near the break points.
    final crackPaint = Paint()
      ..color = const Color(0xFFE06D1F)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final crackL = Path()
      ..moveTo(cx - rx - 18, cy + 4)
      ..lineTo(cx - rx - 6, cy - 10)
      ..lineTo(cx - rx - 10, cy + 2)
      ..lineTo(cx - rx + 2, cy + 12);
    canvas.drawPath(crackL, crackPaint);

    // Figure-8 infinity road loop.
    final path = Path()
      ..moveTo(cx, cy)
      ..cubicTo(cx - rx * 0.55, cy - ry * 1.4, cx - rx, cy - ry * 1.15, cx - rx, cy)
      ..cubicTo(cx - rx, cy + ry * 1.15, cx - rx * 0.55, cy + ry * 1.4, cx, cy)
      ..cubicTo(cx + rx * 0.55, cy - ry * 1.4, cx + rx, cy - ry * 1.15, cx + rx, cy)
      ..cubicTo(cx + rx, cy + ry * 1.15, cx + rx * 0.55, cy + ry * 1.4, cx, cy);

    final roadPaint = Paint()
      ..color = const Color(0xFF473C32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, roadPaint);

    // Moving glowing dashed lane line.
    final dashPaint = Paint()
      ..color = const Color(0xFFF6C473)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      final len = metric.length;
          }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

