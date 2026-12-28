class ExtraPack {
  final String id;
  final String icon;
  final String title;
  final String description;
  final String sizeLabel;
  final String downloadUrl;
  final bool installed;
  final bool downloading;

  const ExtraPack({
    required this.id,
    required this.icon,
    required this.title,
    required this.description,
    required this.sizeLabel,
    required this.downloadUrl,
    this.installed = false,
    this.downloading = false,
  });

  ExtraPack copyWith({bool? installed, bool? downloading}) {
    return ExtraPack(
      id: id,
      icon: icon,
      title: title,
      description: description,
      sizeLabel: sizeLabel,
      downloadUrl: downloadUrl,
      installed: installed ?? this.installed,
      downloading: downloading ?? this.downloading,
    );
  }
}
