import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/solve_question_response.dart';
import 'models/math_workflow_model.dart';
import 'home_screen.dart';
import 'services/app_language_service.dart';

class SolveMethodScreen extends StatefulWidget {
  final SolveQuestionResponse solveResponse;
  final String langCode;

  const SolveMethodScreen({
    super.key,
    required this.solveResponse,
    required this.langCode,
  });

  @override
  State<SolveMethodScreen> createState() => _SolveMethodScreenState();
}

class _SolveMethodScreenState extends State<SolveMethodScreen> {
  late List<WorkflowStep> _shuffledSteps;
  late List<WorkflowStep> _correctSteps;
  bool _isChecked = false;
  bool _isSuccess = false;
  String _feedbackMessage = "";

  @override
  void initState() {
    super.initState();
    _correctSteps = widget.solveResponse.analysis.workflow;
    _initializeGame();
  }

  void _initializeGame() {
    _shuffledSteps = List.from(_correctSteps);
    // Shuffle only if there's more than 1 step
    if (_shuffledSteps.length > 1) {
      int attempts = 0;
      do {
        _shuffledSteps.shuffle();
        attempts++;
      } while (_isOrderCorrect() && attempts < 20);
    }
    _isChecked = false;
    _isSuccess = false;
    _feedbackMessage = "";
  }

  bool _isOrderCorrect() {
    for (int i = 0; i < _shuffledSteps.length; i++) {
      if (_shuffledSteps[i].step != _correctSteps[i].step) {
        return false;
      }
    }
    return true;
  }

  void _checkSequence() {
    setState(() {
      _isChecked = true;
      if (_isOrderCorrect()) {
        _isSuccess = true;
        _feedbackMessage = AppLanguageService.translate("correct_seq_feedback");
      } else {
        _isSuccess = false;
        _feedbackMessage = AppLanguageService.translate("incorrect_seq_feedback");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLanguageService.currentLanguage,
      builder: (context, currentLangCode, _) {
        if (_isSuccess) {
          return _buildSuccessScreen();
        }

        final questionText = widget.solveResponse.translations.getByCode(widget.langCode);

        return Scaffold(
          backgroundColor: const Color(0xFFFAF7EE),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              AppLanguageService.translate("solve_sequence_game"),
              style: GoogleFonts.inter(
                color: Colors.grey[700],
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.black),
                onPressed: () {
                  setState(() {
                    _initializeGame();
                  });
                },
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        // Minimized problem preview card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Q", style: TextStyle(color: Color(0xFF3F51B5), fontWeight: FontWeight.bold, fontSize: 12)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  questionText,
                                  style: GoogleFonts.inter(color: Colors.grey[600], fontSize: 12, height: 1.4),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          AppLanguageService.translate("arrange_solving_blocks"),
                          style: GoogleFonts.dmSerifDisplay(
                            fontSize: 32,
                            color: const Color(0xFF283593),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppLanguageService.translate("solve_sequence_desc"),
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            color: Colors.grey[600],
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 24),

                        if (_isChecked && !_isSuccess) _buildFeedbackBox(false),

                        // The tactile step reordering list
                        Theme(
                          data: Theme.of(context).copyWith(
                            canvasColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                          ),
                          child: ReorderableListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _shuffledSteps.length,
                            itemBuilder: (context, index) {
                              final step = _shuffledSteps[index];
                              return _buildStepCard(step, index, key: ValueKey(step.expression));
                            },
                            onReorder: (oldIndex, newIndex) {
                              setState(() {
                                if (newIndex > oldIndex) {
                                  newIndex -= 1;
                                }
                                final item = _shuffledSteps.removeAt(oldIndex);
                                _shuffledSteps.insert(newIndex, item);
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
                // Bottom Action Actions
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _initializeGame();
                          });
                        },
                        child: Container(
                          height: 56,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              children: [
                                const Icon(Icons.refresh, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  AppLanguageService.translate("reset"),
                                  style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _checkSequence,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3F51B5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppLanguageService.translate("check_sequence"),
                                    style: GoogleFonts.inter(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStepCard(WorkflowStep step, int displayIndex, {required Key key}) {
    // Styling depending on operation type
    Color opColor = const Color(0xFF3F51B5);
    Color cardBg = Colors.white;

    switch (step.operation.toLowerCase()) {
      case 'add':
      case 'addition':
      case 'sum':
        opColor = const Color(0xFF2E7D32); // Green
        break;
      case 'subtract':
      case 'subtraction':
      case 'minus':
        opColor = const Color(0xFF00897B); // Teal
        break;
      case 'multiply':
      case 'multiplication':
      case 'times':
        opColor = const Color(0xFFF4511E); // Orange
        break;
      case 'divide':
      case 'division':
        opColor = const Color(0xFF8E24AA); // Purple
        break;
    }

    return Container(
      key: key,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Row(
          children: [
            // Bold Color Accent Sidebar
            Container(
              width: 12,
              height: 110,
              color: opColor,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: opColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            AppLanguageService.translate(step.operation.toLowerCase(), widget.langCode).toUpperCase(),
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: opColor,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "${step.expression} = ${step.result}",
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppLanguageService.translateDynamicAnalysis(step.explanation, widget.langCode),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.grey[600],
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Tactile Reorder Handles
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ReorderableDragStartListener(
                index: displayIndex,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.drag_handle, color: Colors.grey[400], size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedbackBox(bool isCorrect) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: isCorrect ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isCorrect ? Colors.green[200]! : Colors.red[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset('assets/bee_mascot_peeking.png', width: 44, height: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCorrect
                      ? AppLanguageService.translate("correct_label")
                      : AppLanguageService.translate("cikgu_bee_says"),
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isCorrect ? Colors.green[800] : Colors.red[800],
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _feedbackMessage,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isCorrect ? Colors.green[900] : Colors.red[900],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessScreen() {
    final finalAnswer = widget.solveResponse.analysis.finalAnswer;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7EE),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Celebrating Bee Mascot
              Center(
                child: Image.asset(
                  'assets/bee_mascot.png',
                  width: 140,
                  height: 140,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                AppLanguageService.translate("woohoo"),
                style: GoogleFonts.dmSerifDisplay(
                  fontSize: 48,
                  color: const Color(0xFF283593),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppLanguageService.translate("solved_entire_puzzle"),
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 32),
              // Final Answer Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EAF6),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF3F51B5).withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      AppLanguageService.translate("final_math_answer_label"),
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF3F51B5),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppLanguageService.translateDynamicAnalysis(finalAnswer, widget.langCode),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSerifDisplay(
                        fontSize: 32,
                        color: const Color(0xFF283593),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // Home button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to HomeScreen and clear routing stack
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const HomeScreen()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3F51B5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppLanguageService.translate("back_to_home"),
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.home_outlined, color: Colors.white, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
