import 'package:material_ui/material_ui.dart';
import '../models/currency.dart';
import '../services/app_state.dart';

class SettingsScreen extends StatelessWidget {
  final AppState appState;
  const SettingsScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final s = appState;
    final isDark = s.darkMode;
    final surface = isDark ? const Color(0xFF241E19) : Colors.white;
    final surface2 = isDark ? const Color(0xFF302720) : const Color(0xFFFEF1DC);
    final border = isDark ? const Color(0xFF4B3B2E) : const Color(0xFFE6CCA5);
    const accent = Color(0xFFE06D1F);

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '🌍 العملة العربية',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              const Text(
                'تتغيّر أسعار الأجرة وفئات الأوراق واسم العملة في الرسائل تلقائياً.',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: ArabCurrency.all.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 2.8,
                ),
                itemBuilder: (_, i) {
                  final c = ArabCurrency.all[i];
                  final selected = c.id == s.currencyId;
                  return InkWell(
                    onTap: () => s.setCurrency(c.id),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: selected ? accent : surface2,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? accent : border,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${c.flag} ${c.country}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: selected ? Colors.white : null,
                            ),
                          ),
                          Text(
                            c.unit,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? Colors.white70
                                  : (isDark
                                      ? const Color(0xFFBFA994)
                                      : const Color(0xFF755E4A)),
                            ),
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
        Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
          ),
          child: Column(
            children: [
              SwitchListTile(
                title: const Text(
                  'الوضع الليلي',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                subtitle: const Text(
                  'مريح للعين أثناء اللعب ليلاً',
                  style: TextStyle(fontSize: 12),
                ),
                value: s.darkMode,
                onChanged: s.toggleDarkMode,
              ),
              Divider(height: 1, color: border),
              SwitchListTile(
                title: const Text(
                  'الاهتزاز والمؤثرات',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                subtitle: const Text(
                  'تفاعل خفيف عند ظهور الأيادي والورقة الضخمة',
                  style: TextStyle(fontSize: 12),
                ),
                value: s.soundEnabled,
                onChanged: s.toggleSound,
              ),
              Divider(height: 1, color: border),
              SwitchListTile(
                title: const Text(
                  'محاكاة الاتصال بالإنترنت',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                subtitle: const Text(
                  'لاختبار شريط الخريطة وإعلان الـ 3 جولات وتحميل الحزم',
                  style: TextStyle(fontSize: 12),
                ),
                value: s.simulateOnline,
                onChanged: s.setSimulateOnline,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: s.completed60
                    ? null
                    : () {
                        final doneCount = (s.unlockedUpTo - 1).clamp(0, 60);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'المشوار اللانهائي يفتح بعد اجتياز 60 مرحلة (تقدّمك: $doneCount / 60)',
                            ),
                          ),
                        );
                      },
                icon: Icon(
                  s.completed60 ? Icons.all_inclusive : Icons.lock_rounded,
                  size: 18,
                ),
                label: Text(
                  s.completed60 ? '∞ مفتوح' : '∞ مقفل',
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: s.resetProgress,
                icon: const Icon(Icons.restart_alt, size: 18),
                label: const Text('تصفير التقدم'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
