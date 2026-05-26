import 'translation_model.dart';
import 'question_analysis_model.dart';

class SolveQuestionResponse {
  final String ocrText;
  final TranslationModel translations;
  final QuestionAnalysisModel analysis;
  final Map<String, Map<String, String>> analysisTranslations;

  SolveQuestionResponse({
    required this.ocrText,
    required this.translations,
    required this.analysis,
    required this.analysisTranslations,
  });

  factory SolveQuestionResponse.fromJson(Map<String, dynamic> json) {
    final Map<String, Map<String, String>> parsedTranslations = {};
    final translationsJson = json['analysis_translations'] as Map?;
    if (translationsJson != null) {
      translationsJson.forEach((lang, value) {
        if (value is Map) {
          final Map<String, String> langMap = {};
          value.forEach((k, v) {
            langMap[k.toString()] = v.toString();
          });
          parsedTranslations[lang.toString()] = langMap;
        }
      });
    }

    return SolveQuestionResponse(
      ocrText: json['ocr_text'] ?? '',
      translations: TranslationModel.fromJson(json['translations'] ?? {}),
      analysis: QuestionAnalysisModel.fromJson(json['analysis'] ?? {}),
      analysisTranslations: parsedTranslations,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ocr_text': ocrText,
      'translations': translations.toJson(),
      'analysis': analysis.toJson(),
      'analysis_translations': analysisTranslations,
    };
  }
}
