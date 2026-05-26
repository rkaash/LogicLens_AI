import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/solve_question_response.dart';
import 'understand_finding_screen.dart';
import 'services/app_language_service.dart';

class UnderstandMissingScreen extends StatefulWidget {
  final SolveQuestionResponse solveResponse;
  final String langCode;

  const UnderstandMissingScreen({
    super.key,
    required this.solveResponse,
    required this.langCode,
  });

  @override
  State<UnderstandMissingScreen> createState() => _UnderstandMissingScreenState();
}

class _UnderstandMissingScreenState extends State<UnderstandMissingScreen> {
  int? selectedOption;
  bool showHint = false;
  bool checked = false;
  late List<String> options;
  late int correctIndex;
  late bool hasMissing;

  @override
  void initState() {
    super.initState();
    final missingList = widget.solveResponse.analysis.missing;
    final correctText = missingList.isNotEmpty
        ? AppLanguageService.translateDynamicAnalysis(missingList[0], widget.langCode)
        : "None";

    hasMissing = correctText.toLowerCase() != "none" && correctText.trim().isNotEmpty;

    if (hasMissing) {
      final dbOptions = widget.solveResponse.analysis.missingOptions;
      if (dbOptions.length >= 3) {
        // Map elements through translateDynamicAnalysis for localization support
        options = dbOptions
            .map((opt) => AppLanguageService.translateDynamicAnalysis(opt, widget.langCode))
            .toList();
        
        // Ensure the correct text is in our options. If not, insert it dynamically.
        if (!options.contains(correctText)) {
          options[0] = correctText;
        }
        options.shuffle();
      } else {
        final rawOptions = [
          correctText,
          AppLanguageService.translate("missing_opt_groups", widget.langCode),
          AppLanguageService.translate("missing_opt_final", widget.langCode),
        ];
        options = List.from(rawOptions)..shuffle();
      }
      correctIndex = options.indexOf(correctText);
    } else {
      options = [];
      correctIndex = -1;
    }
  }

  void _resetQuiz() {
    setState(() {
      selectedOption = null;
      showHint = false;
      checked = false;
      if (hasMissing) {
        final missingList = widget.solveResponse.analysis.missing;
        final correctText = missingList.isNotEmpty
            ? AppLanguageService.translateDynamicAnalysis(missingList[0], widget.langCode)
            : "None";
        final dbOptions = widget.solveResponse.analysis.missingOptions;
        if (dbOptions.length >= 3) {
          options = dbOptions
              .map((opt) => AppLanguageService.translateDynamicAnalysis(opt, widget.langCode))
              .toList();
          if (!options.contains(correctText)) {
            options[0] = correctText;
          }
          options.shuffle();
        } else {
          final rawOptions = [
            correctText,
            AppLanguageService.translate("missing_opt_groups", widget.langCode),
            AppLanguageService.translate("missing_opt_final", widget.langCode),
          ];
          options = List.from(rawOptions)..shuffle();
        }
        correctIndex = options.indexOf(correctText);
      }
    });
  }

  void _showSuccessDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Success",
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (context, anim1, anim2) {
        return const SizedBox.shrink();
      },
      transitionBuilder: (context, anim1, anim2, child) {
        final curve = CurvedAnimation(parent: anim1, curve: Curves.elasticOut);
        return ScaleTransition(
          scale: curve,
          child: Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            elevation: 8,
            backgroundColor: const Color(0xFFFAF7EE),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE8EAF6),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Text("🐝", style: TextStyle(fontSize: 48)),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      AppLanguageService.translate("cikgu_bee_says"),
                      style: GoogleFonts.dmSerifDisplay(
                        fontSize: 26,
                        color: const Color(0xFF283593),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppLanguageService.translate("correct_quiz_desc"),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: Colors.grey[700],
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Close dialog
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UnderstandFindingScreen(
                                solveResponse: widget.solveResponse,
                                langCode: widget.langCode,
                              ),
                            ),
                          ).then((_) {
                            _resetQuiz(); // Reset board if they ever navigate back!
                          });
                        },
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
                                AppLanguageService.translate("next_what_to_find"),
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final questionText = widget.solveResponse.translations.getByCode(widget.langCode);

    return ValueListenableBuilder<String>(
      valueListenable: AppLanguageService.currentLanguage,
      builder: (context, currentLangCode, _) {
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
              AppLanguageService.translate("step_4_5"),
              style: GoogleFonts.inter(
                color: Colors.grey[500],
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Center(
                  child: AppLanguageService.buildLanguagePicker(context),
                ),
              ),
              const SizedBox(width: 12),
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
                        // Progress Bar
                        Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              children: [
                                Text(
                                  AppLanguageService.translate("step_4_5"),
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFFF57C00), // Warm orange theme color
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: TweenAnimationBuilder<double>(
                                      tween: Tween<double>(begin: 0.0, end: 4 / 6),
                                      duration: const Duration(milliseconds: 800),
                                      curve: Curves.easeOutCubic,
                                      builder: (context, val, child) {
                                        return LinearProgressIndicator(
                                          value: val,
                                          backgroundColor: Colors.black12,
                                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF81C784)),
                                          minHeight: 8,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 24),
                        Text(
                          AppLanguageService.translate("whats_missing"),
                          style: GoogleFonts.dmSerifDisplay(
                            fontSize: 32,
                            color: const Color(0xFF283593),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Question Preview Card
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
                          hasMissing
                              ? AppLanguageService.translate("whats_missing_desc")
                              : AppLanguageService.translate("single_step_desc"),
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            color: Colors.grey[950],
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (showHint && hasMissing) _buildHintBox(),
                        const SizedBox(height: 16),
                        if (hasMissing) ...[
                          for (int i = 0; i < options.length; i++) ...[
                            _buildOption(i, String.fromCharCode(65 + i), options[i]),
                            const SizedBox(height: 12),
                          ],
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8EAF6),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Image.asset('assets/bee_mascot.png', width: 44, height: 44),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    AppLanguageService.translate("fast_solve_desc"),
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: const Color(0xFF283593),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        if (!showHint && hasMissing) _buildHintLock(),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
                // Bottom Action
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    children: [
                      if (!hasMissing) ...[
                        Expanded(
                          child: SizedBox(
                            height: 56,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => UnderstandFindingScreen(
                                      solveResponse: widget.solveResponse,
                                      langCode: widget.langCode,
                                    ),
                                  ),
                                ).then((_) {
                                  _resetQuiz();
                                });
                              },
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
                                      AppLanguageService.translate("next_what_to_find"),
                                      style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.arrow_forward,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ] else if (checked && selectedOption != correctIndex && showHint) ...[
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              // Clear selected so they can try again
                              setState(() {
                                selectedOption = null;
                                showHint = false;
                                checked = false;
                              });
                            },
                            child: Container(
                              height: 56,
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF9C4),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFFFFF59D)),
                              ),
                              child: Center(
                                child: Text(
                                  AppLanguageService.translate("try_again"),
                                  style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFFE65100)),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildOption(int index, String letter, String text) {
    bool isSelected = selectedOption == index;
    bool isCorrect = checked && index == correctIndex;
    bool isWrong = checked && isSelected && index != correctIndex;

    Color cardBg = Colors.white;
    Color borderCol = Colors.black12;
    Color letterBg = const Color(0xFFF5F5F5);
    Color textCol = Colors.black87;

    if (isSelected) {
      cardBg = const Color(0xFFE8EAF6);
      borderCol = const Color(0xFF3F51B5);
      letterBg = const Color(0xFF3F51B5);
      textCol = const Color(0xFF3F51B5);
    }

    if (checked) {
      if (isCorrect) {
        cardBg = const Color(0xFFE8F5E9);
        borderCol = Colors.green;
        letterBg = Colors.green;
        textCol = Colors.green[800]!;
      } else if (isWrong) {
        cardBg = const Color(0xFFFFEBEE);
        borderCol = Colors.red;
        letterBg = Colors.red;
        textCol = Colors.red[800]!;
      }
    }

    return GestureDetector(
      onTap: checked
          ? null
          : () {
              setState(() {
                selectedOption = index;
                checked = true;
                showHint = true;
              });
              if (index == correctIndex) {
                _showSuccessDialog();
              }
            },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderCol,
            width: isSelected || isCorrect ? 2.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: letterBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  letter,
                  style: GoogleFonts.inter(
                    color: isSelected || isCorrect || isWrong ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: isSelected || isCorrect ? FontWeight.bold : FontWeight.normal,
                  color: textCol,
                ),
              ),
            ),
            if (checked && isCorrect) const Icon(Icons.check_circle, color: Colors.green, size: 20),
            if (checked && isWrong) const Icon(Icons.cancel, color: Colors.red, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHintLock() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline, color: Colors.grey, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLanguageService.translate("hint_lock_title"),
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Text(
                  AppLanguageService.translate("hint_lock_desc"),
                  style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHintBox() {
    final isRight = selectedOption == correctIndex;
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isRight ? const Color(0xFFE8F5E9) : const Color(0xFFFFFDE7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isRight ? Colors.green[200]! : const Color(0xFFFFF9C4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset('assets/bee_mascot.png', width: 40, height: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRight
                      ? AppLanguageService.translate("correct_answer_label")
                      : AppLanguageService.translate("cikgu_bee_hint_label"),
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isRight ? Colors.green[800] : const Color(0xFFE65100),
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isRight
                      ? AppLanguageService.translate("correct_quiz_desc")
                      : AppLanguageService.translate("incorrect_quiz_desc"),
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
