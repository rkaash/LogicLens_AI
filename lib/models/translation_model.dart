class TranslationModel {
  final String en;
  final String ms;
  final String zh;
  final String ta;

  TranslationModel({
    required this.en,
    required this.ms,
    required this.zh,
    required this.ta,
  });

  factory TranslationModel.fromJson(Map<String, dynamic> json) {
    return TranslationModel(
      en: json['en'] ?? '',
      ms: json['ms'] ?? '',
      zh: json['zh'] ?? '',
      ta: json['ta'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'en': en,
      'ms': ms,
      'zh': zh,
      'ta': ta,
    };
  }

  String getByCode(String langCode) {
    switch (langCode.toLowerCase()) {
      case 'ms':
        return ms;
      case 'zh':
        return zh;
      case 'ta':
        return ta;
      case 'en':
      default:
        return en;
    }
  }
}
