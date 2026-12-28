import 'package:material_ui/material_ui.dart';

/// Offline-safe AdMob wrapper.
/// - Banner appears ONLY on the stage map screen when online.
/// - Interstitial triggers after every 3 completed rounds when online.
/// - Never interrupts gameplay or blocks offline usage.
///
/// To connect live AdMob later:
/// 1) `flutter pub add google_mobile_ads`
/// 2) Add your AdMob APPLICATION_ID to AndroidManifest.xml and Info.plist
/// 3) Replace the placeholder UI inside [MapAdBanner] and [maybeShowInterstitial].
class AdService {
  static const int roundsPerInterstitial = 3;

  static Future<void> maybeShowInterstitial(
    BuildContext context, {
    required bool isOnlineSimulated,
    required VoidCallback onResetCounter,
  }) async {
    onResetCounter();
    if (!isOnlineSimulated || !context.mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text(
            'إعلان بيني (AdMob)',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: const Text(
            'يظهر هذا الإعلان الخفيف مرة كل 3 جولات عند توفر إنترنت فقط، ولا يظهر أبداً في وضع الأوفلاين.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('متابعة'),
            ),
          ],
        ),
      ),
    );
  }
}

class MapAdBanner extends StatelessWidget {
  final bool isOnline;
  final bool isDark;

  const MapAdBanner({
    super.key,
    required this.isOnline,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    if (!isOnline) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D241C) : const Color(0xFFFEF1DC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF564433) : const Color(0xFFE5C9A1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.amber.shade700,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'إعلان',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'شريط AdMob صغير — يظهر على شاشة الخريطة فقط',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
