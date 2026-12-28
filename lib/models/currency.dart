class ArabCurrency {
  final String id;
  final String flag;
  final String country;
  final String unit;
  final List<double> baseFares;
  final List<double> bills;
  final List<double> hugeBills;

  const ArabCurrency({
    required this.id,
    required this.flag,
    required this.country,
    required this.unit,
    required this.baseFares,
    required this.bills,
    required this.hugeBills,
  });

  static const List<ArabCurrency> all = [
    ArabCurrency(
      id: 'egp',
      flag: '🇪🇬',
      country: 'مصر',
      unit: 'جنيه',
      baseFares: [3, 4, 5, 6, 7.5, 10, 12.5, 15],
      bills: [10, 20, 50, 100, 200],
      hugeBills: [100, 200],
    ),
    ArabCurrency(
      id: 'sar',
      flag: '🇸🇦',
      country: 'السعودية',
      unit: 'ريال',
      baseFares: [5, 7, 10, 12.5, 15, 20],
      bills: [20, 50, 100],
      hugeBills: [200, 500],
    ),
    ArabCurrency(
      id: 'aed',
      flag: '🇦🇪',
      country: 'الإمارات',
      unit: 'درهم',
      baseFares: [5, 8, 10, 12.5, 15],
      bills: [20, 50, 100],
      hugeBills: [200, 500],
    ),
    ArabCurrency(
      id: 'jod',
      flag: '🇯🇴',
      country: 'الأردن',
      unit: 'دينار',
      baseFares: [1, 1.5, 2, 2.5, 3],
      bills: [5, 10, 20],
      hugeBills: [20, 50],
    ),
    ArabCurrency(
      id: 'iqd',
      flag: '🇮🇶',
      country: 'العراق',
      unit: 'دينار',
      baseFares: [500, 750, 1000, 1500],
      bills: [5000, 10000],
      hugeBills: [25000, 50000],
    ),
    ArabCurrency(
      id: 'mad',
      flag: '🇲🇦',
      country: 'المغرب',
      unit: 'درهم',
      baseFares: [4, 5, 6, 7.5, 10],
      bills: [20, 50, 100],
      hugeBills: [200],
    ),
    ArabCurrency(
      id: 'dzd',
      flag: '🇩🇿',
      country: 'الجزائر',
      unit: 'دينار',
      baseFares: [20, 30, 50, 75, 100],
      bills: [200, 500, 1000],
      hugeBills: [1000, 2000],
    ),
    ArabCurrency(
      id: 'kwd',
      flag: '🇰🇼',
      country: 'الكويت',
      unit: 'دينار',
      baseFares: [0.5, 1, 1.5, 2, 2.5],
      bills: [5, 10],
      hugeBills: [20],
    ),
  ];

  static ArabCurrency byId(String id) =>
      all.firstWhere((c) => c.id == id, orElse: () => all.first);
}

String fmtAmount(double value) {
  final rounded = (value * 100).round() / 100;
  if (rounded == rounded.roundToDouble()) {
    return rounded.round().toString();
  }
  return rounded.toStringAsFixed(rounded * 10 == (rounded * 10).round() ? 1 : 2);
}

double? parseUserNumber(String raw) {
  final cleaned = raw
      .trim()
      .replaceAll('،', '.')
      .replaceAll(',', '.')
      .replaceAll('٠', '0')
      .replaceAll('١', '1')
      .replaceAll('٢', '2')
      .replaceAll('٣', '3')
      .replaceAll('٤', '4')
      .replaceAll('٥', '5')
      .replaceAll('٦', '6')
      .replaceAll('٧', '7')
      .replaceAll('٨', '8')
      .replaceAll('٩', '9');
  if (cleaned.isEmpty) return null;
  return double.tryParse(cleaned);
}
