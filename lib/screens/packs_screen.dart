import 'package:material_ui/material_ui.dart';
import '../services/app_state.dart';

class PacksScreen extends StatelessWidget {
  final AppState appState;
  const PacksScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final s = appState;
    final isDark = s.darkMode;
    final surface = isDark ? const Color(0xFF241E19) : Colors.white;
    final surface2 = isDark ? const Color(0xFF302720) : const Color(0xFFFEF1DC);
    final border = isDark ? const Color(0xFF4B3B2E) : const Color(0xFFE6CCA5);
    const accent = Color(0xFFE06D1F);
    const okColor = Color(0xFF1F8A70);

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📦 أماكن إضافية قابلة للتحميل',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 6),
              Text(
                'حزم بيانات خفيفة (JSON) تُستضاف على GitHub أو Firebase Storage. تُحمّل مرة واحدة بالإنترنت ثم تعمل أوفلاين للأبد بنفس محرك اللعب!',
                style: TextStyle(fontSize: 12, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ...s.packs.map(
          (pack) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: surface2,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border),
                  ),
                  child: Center(
                    child: Text(pack.icon, style: const TextStyle(fontSize: 24)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pack.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        pack.description,
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pack.installed
                            ? '✓ محفوظة أوفلاين للأبد'
                            : pack.downloading
                                ? 'جاري التحميل...'
                                : 'الحجم: ${pack.sizeLabel}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: pack.installed ? okColor : accent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: (pack.installed || pack.downloading)
                      ? null
                      : () async {
                          final ok = await s.downloadPack(pack.id);
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'فعّل "محاكاة الاتصال بالإنترنت" من الإعدادات لتجربة التحميل.',
                                ),
                              ),
                            );
                          }
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: pack.installed ? okColor : accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    pack.installed
                        ? 'جاهز'
                        : pack.downloading
                            ? '...'
                            : 'تحميل',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
