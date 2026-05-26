class WorkflowStep {
  final int step;
  final String operation;
  final String expression;
  final String explanation;
  final String result;

  WorkflowStep({
    required this.step,
    required this.operation,
    required this.expression,
    required this.explanation,
    required this.result,
  });

  factory WorkflowStep.fromJson(Map<String, dynamic> json) {
    return WorkflowStep(
      step: json['step'] ?? 1,
      operation: json['operation'] ?? '',
      expression: json['expression'] ?? '',
      explanation: json['explanation'] ?? '',
      result: json['result']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'step': step,
      'operation': operation,
      'expression': expression,
      'explanation': explanation,
      'result': result,
    };
  }
}

class MathWorkflowModel {
  final List<WorkflowStep> workflow;
  final String finalAnswer;

  MathWorkflowModel({
    required this.workflow,
    required this.finalAnswer,
  });

  factory MathWorkflowModel.fromJson(Map<String, dynamic> json) {
    return MathWorkflowModel(
      workflow: (json['workflow'] as List? ?? [])
          .map((w) => WorkflowStep.fromJson(w))
          .toList(),
      finalAnswer: json['final_answer'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'workflow': workflow.map((w) => w.toJson()).toList(),
      'final_answer': finalAnswer,
    };
  }
}
