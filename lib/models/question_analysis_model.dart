import 'math_workflow_model.dart';

class GivenFact {
  final String fact;
  final String value;

  GivenFact({
    required this.fact,
    required this.value,
  });

  factory GivenFact.fromJson(Map<String, dynamic> json) {
    return GivenFact(
      fact: json['fact'] ?? '',
      value: json['value'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fact': fact,
      'value': value,
    };
  }
}

class BarModelSegment {
  final String value;
  final bool isEmpty;

  BarModelSegment({
    required this.value,
    required this.isEmpty,
  });

  factory BarModelSegment.fromJson(Map<String, dynamic> json) {
    return BarModelSegment(
      value: json['value']?.toString() ?? '',
      isEmpty: json['is_empty'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'is_empty': isEmpty,
    };
  }
}

class BarModelItem {
  final String label;
  final List<BarModelSegment> segments;

  BarModelItem({
    required this.label,
    required this.segments,
  });

  factory BarModelItem.fromJson(Map<String, dynamic> json) {
    return BarModelItem(
      label: json['label'] ?? '',
      segments: (json['segments'] as List? ?? [])
          .map((s) => BarModelSegment.fromJson(Map<String, dynamic>.from(s)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'segments': segments.map((s) => s.toJson()).toList(),
    };
  }
}

class BarModelComparison {
  final int targetBarIndex;
  final List<int> targetSegmentIndices;
  final String value;

  BarModelComparison({
    required this.targetBarIndex,
    required this.targetSegmentIndices,
    required this.value,
  });

  factory BarModelComparison.fromJson(Map<String, dynamic> json) {
    return BarModelComparison(
      targetBarIndex: json['target_bar_index'] ?? 0,
      targetSegmentIndices: List<int>.from(json['target_segment_indices'] ?? []),
      value: json['value']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'target_bar_index': targetBarIndex,
      'target_segment_indices': targetSegmentIndices,
      'value': value,
    };
  }
}

class BarModelSolution {
  final String label;
  final String expression;
  final String result;
  final String answerSentence;

  BarModelSolution({
    required this.label,
    required this.expression,
    required this.result,
    required this.answerSentence,
  });

  factory BarModelSolution.fromJson(Map<String, dynamic> json) {
    return BarModelSolution(
      label: json['label'] ?? '',
      expression: json['expression'] ?? '',
      result: json['result']?.toString() ?? '',
      answerSentence: json['answer_sentence'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'expression': expression,
      'result': result,
      'answer_sentence': answerSentence,
    };
  }
}

class BarModelData {
  final List<BarModelItem> bars;
  final BarModelComparison comparison;
  final BarModelSolution solution;

  BarModelData({
    required this.bars,
    required this.comparison,
    required this.solution,
  });

  factory BarModelData.fromJson(Map<String, dynamic> json) {
    return BarModelData(
      bars: (json['bars'] as List? ?? [])
          .map((b) => BarModelItem.fromJson(Map<String, dynamic>.from(b)))
          .toList(),
      comparison: BarModelComparison.fromJson(json['comparison'] ?? {}),
      solution: BarModelSolution.fromJson(json['solution'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bars': bars.map((b) => b.toJson()).toList(),
      'comparison': comparison.toJson(),
      'solution': solution.toJson(),
    };
  }
}

class QuestionAnalysisModel {
  final String originalQuestion;
  final List<GivenFact> given;
  final List<String> missing;
  final List<String> missingOptions;
  final String finding;
  final List<String> findingOptions;
  final List<String> operationNeeded;
  final List<WorkflowStep> workflow;
  final String finalAnswer;
  final BarModelData barModel;

  QuestionAnalysisModel({
    required this.originalQuestion,
    required this.given,
    required this.missing,
    required this.missingOptions,
    required this.finding,
    required this.findingOptions,
    required this.operationNeeded,
    required this.workflow,
    required this.finalAnswer,
    required this.barModel,
  });

  factory QuestionAnalysisModel.fromJson(Map<String, dynamic> json) {
    final findingText = json['finding'] ?? '';
    var optionsList = List<String>.from(json['finding_options'] ?? []);
    if (optionsList.isEmpty && findingText.isNotEmpty) {
      optionsList = [
        findingText,
        "Total items counted",
        "Unknown value to find"
      ];
    }

    final missingList = List<String>.from(json['missing'] ?? []);
    var missingOptsList = List<String>.from(json['missing_options'] ?? []);
    if (missingOptsList.isEmpty && missingList.isNotEmpty) {
      missingOptsList = [
        missingList[0],
        "The number of groups or sets",
        "The final total result of the question"
      ];
    }

    // Dynamic fallback for BarModelData if missing
    final barModelDataJson = json['bar_model'];
    final BarModelData barModelParsed = barModelDataJson != null
        ? BarModelData.fromJson(Map<String, dynamic>.from(barModelDataJson))
        : BarModelData(
            bars: [ BarModelItem(label: "Value", segments: [BarModelSegment(value: "0", isEmpty: true)]) ],
            comparison: BarModelComparison(targetBarIndex: 0, targetSegmentIndices: [0], value: "0"),
            solution: BarModelSolution(label: "Solve", expression: "0 + 0", result: "0", answerSentence: "Please try a valid question."),
          );

    return QuestionAnalysisModel(
      originalQuestion: json['original_question'] ?? '',
      given: (json['given'] as List? ?? [])
          .map((g) {
            if (g is Map) {
              return GivenFact.fromJson(Map<String, dynamic>.from(g));
            } else {
              // Safe fallback for String
              final str = g.toString();
              if (str.contains(':')) {
                final parts = str.split(':');
                return GivenFact(fact: parts[0].trim(), value: parts.sublist(1).join(':').trim());
              }
              return GivenFact(fact: str, value: '');
            }
          })
          .toList(),
      missing: missingList,
      missingOptions: missingOptsList,
      finding: findingText,
      findingOptions: optionsList,
      operationNeeded: List<String>.from(json['operation_needed'] ?? []),
      workflow: (json['workflow'] as List? ?? [])
          .map((w) => WorkflowStep.fromJson(w))
          .toList(),
      finalAnswer: json['final_answer'] ?? '',
      barModel: barModelParsed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'original_question': originalQuestion,
      'given': given.map((g) => g.toJson()).toList(),
      'missing': missing,
      'missing_options': missingOptions,
      'finding': finding,
      'finding_options': findingOptions,
      'operation_needed': operationNeeded,
      'workflow': workflow.map((w) => w.toJson()).toList(),
      'final_answer': finalAnswer,
      'bar_model': barModel.toJson(),
    };
  }
}

