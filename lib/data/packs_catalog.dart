import '../models/extra_pack.dart';

class PacksCatalog {
  /// Replace base URL with your GitHub Releases / Firebase Storage bucket when hosting live packs.
  static const String baseHostingUrl =
      'https://raw.githubusercontent.com/example/ojrat-packs/main';

  static const List<ExtraPack> defaults = [
    ExtraPack(
      id: 'cashier',
      icon: '🛒',
      title: 'كاشير سوبر ماركت',
      description: 'فواتير عملاء سريعين وباقي من ورق كبير في الطابور.',
      sizeLabel: '140 KB',
      downloadUrl: '$baseHostingUrl/cashier_pack.json',
    ),
    ExtraPack(
      id: 'accountant',
      icon: '📊',
      title: 'محاسب شركة',
      description: 'مطابقة عهد يومية ومصاريف متفرقة وأرصدة.',
      sizeLabel: '185 KB',
      downloadUrl: '$baseHostingUrl/accountant_pack.json',
    ),
    ExtraPack(
      id: 'kiosk',
      icon: '🏪',
      title: 'كشك الفكة',
      description: 'تقفيل حساب كروت شحن ومشروبات بدون آلة حاسبة.',
      sizeLabel: '95 KB',
      downloadUrl: '$baseHostingUrl/kiosk_pack.json',
    ),
    ExtraPack(
      id: 'market',
      icon: '🥬',
      title: 'سوق الخضار',
      description: 'أنصاص وأرباع كيلو وأوزان متلاحقة بسرعة.',
      sizeLabel: '120 KB',
      downloadUrl: '$baseHostingUrl/market_pack.json',
    ),
  ];
}
