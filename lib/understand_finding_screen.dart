import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/solve_question_response.dart';
import 'bar_model_screen.dart';
import 'services/app_language_service.dart';

class UnderstandFindingScreen extends StatefulWidget {
  final SolveQuestionResponse solveResponse;
  final String langCode;

  const UnderstandFindingScreen({
    super.key,
    required this.solveResponse,
    required this.langCode,
  });

  @override
  State<UnderstandFindingScreen> createState() => _UnderstandFindingScreenState();
}

class _UnderstandFindingScreenState extends State<UnderstandFindingScreen> {
  late List<String> shuffledOptions;
  late int correctIndex;
  int? selectedOptionIndex;
  bool isAllCorrect = false;
  bool checked = false;
  bool showHint = false;

  @override
  void initState() {
    super.initState();
    final rawOptions = widget.solveResponse.analysis.findingOptions;
    final correctRaw = widget.solveResponse.analysis.finding;
    
    final correctTranslated = AppLanguageService.translateDynamicAnalysis(correctRaw, widget.langCode);

    // Translate all raw options
    var optionsList = rawOptions
        .map((o) => AppLanguageService.translateDynamicAnalysis(o, widget.langCode))
        .toList();

    // Ensure the correct answer is definitely present in the options pool
    if (!optionsList.contains(correctTranslated)) {
      optionsList.add(correctTranslated);
    }

    // De-duplicate
    optionsList = optionsList.toSet().toList();

    // Fallbacks if less than 3
    if (optionsList.length < 3) {
      if (!optionsList.contains("Total items left")) optionsList.add("Total items left");
      if (!optionsList.contains("The remaining amount")) optionsList.add("The remaining amount");
    }

    // Shuffle and keep reference to correct answer index
    shuffledOptions = List.from(optionsList)..shuffle();
    correctIndex = shuffledOptions.indexOf(correctTranslated);
  }

  void _onOptionSelected(int index) {
    if (isAllCorrect) return; // Already solved!
    setState(() {
      selectedOptionIndex = index;
      checked = true;
      if (index == correctIndex) {
        isAllCorrect = true;
        showHint = false;
        // Trigger custom modal celebration
        _showCelebrationDialog();
      } else {
        isAllCorrect = false;
        showHint = true;
      }
    });
  }

  void _showCelebrationDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Celebration",
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (context, anim1, anim2) {
        return const SizedBox.shrink();
      },
      transitionBuilder: (context, anim1, anim2, child) {
        final curve = CurvedAnimation(parent: anim1, curve: Curves.elasticOut);
        return ScaleTransition(
          scale: curve,
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            elevation: 10,
            backgroundColor: const Color(0xFFFAF7EE),
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFF9C4),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.emoji_events,
                        size: 64,
                        color: Color(0xFFFFB300),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppLanguageService.translate("woohoo"),
                      style: GoogleFonts.dmSerifDisplay(
                        fontSize: 28,
                        color: const Color(0xFF283593),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppLanguageService.translate("finding_celebration"),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: Colors.grey[700],
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Image.asset(
                      'assets/bee_mascot.png',
                      width: 100,
                      height: 100,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Close celebration dialog
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BarModelScreen(
                                solveResponse: widget.solveResponse,
                                langCode: widget.langCode,
                              ),
                            ),
                          ).then((_) {
                            // Reset step 5 board state when popping back!
                            setState(() {
                              selectedOptionIndex = null;
                              checked = false;
                              isAllCorrect = false;
                              showHint = false;
                            });
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          AppLanguageService.translate("continue_btn"),
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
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
              AppLanguageService.translate("step_5_5"),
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
                                  AppLanguageService.translate("step_5_5"),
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
                                      tween: Tween<double>(begin: 0.0, end: 5 / 6),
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
                          AppLanguageService.translate("whats_finding"),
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
                        const SizedBox(height: 28),
                        Text(
                          AppLanguageService.translate("select_correct_finding"),
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF3F51B5),
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Options list
                        Column(
                          children: List.generate(shuffledOptions.length, (index) {
                            final option = shuffledOptions[index];
                            final isSelected = selectedOptionIndex == index;
                            final isCorrectChoice = index == correctIndex;
                            
                            Color cardBg = Colors.white;
                            Color cardBorder = Colors.black12;
                            Widget? feedbackIcon;

                            if (checked && isSelected) {
                              if (isCorrectChoice) {
                                cardBg = const Color(0xFFE8F5E9);
                                cardBorder = const Color(0xFF2E7D32);
                                feedbackIcon = const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 24);
                              } else {
                                cardBg = const Color(0xFFFFEBEE);
                                cardBorder = const Color(0xFFC62828);
                                feedbackIcon = const Icon(Icons.cancel, color: Color(0xFFC62828), size: 24);
                              }
                            } else if (isSelected) {
                              cardBg = const Color(0xFFE8EAF6);
                              cardBorder = const Color(0xFF3F51B5);
                            }

                            // If we solved it, show correct option in green even if not selected
                            if (isAllCorrect && isCorrectChoice) {
                              cardBg = const Color(0xFFE8F5E9);
                              cardBorder = const Color(0xFF2E7D32);
                              feedbackIcon = const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 24);
                            }

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeInOut,
                                decoration: BoxDecoration(
                                  color: cardBg,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: cardBorder, width: isSelected || (isAllCorrect && isCorrectChoice) ? 2 : 1),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.02),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    )
                                  ]
                                ),
                                child: InkWell(
                                  onTap: () => _onOptionSelected(index),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                    child: Row(
                                      children: [
                                        // Custom Radio button indicator
                                        Container(
                                          width: 22,
                                          height: 22,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: isSelected || (isAllCorrect && isCorrectChoice) ? const Color(0xFF3F51B5) : Colors.grey,
                                              width: 2,
                                            ),
                                            color: isSelected || (isAllCorrect && isCorrectChoice) ? const Color(0xFF3F51B5) : Colors.transparent,
                                          ),
                                          child: isSelected || (isAllCorrect && isCorrectChoice)
                                              ? const Center(
                                                  child: Icon(Icons.circle, size: 10, color: Colors.white),
                                                )
                                              : null,
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Text(
                                            option,
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              fontWeight: isSelected || (isAllCorrect && isCorrectChoice) ? FontWeight.bold : FontWeight.normal,
                                              color: isSelected || (isAllCorrect && isCorrectChoice) ? const Color(0xFF1A237E) : Colors.grey[800],
                                            ),
                                          ),
                                        ),
                                        if (feedbackIcon != null) ...[
                                          const SizedBox(width: 12),
                                          feedbackIcon,
                                        ]
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                        
                        const SizedBox(height: 30),
                        _buildMascotMessage(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMascotMessage() {
    String mascotText = AppLanguageService.translate("finding_hint");
    Color bubbleColor = const Color(0xFF3F51B5);

    if (checked) {
      if (isAllCorrect) {
        mascotText = AppLanguageService.translate("correct_finding");
        bubbleColor = const Color(0xFF2E7D32);
      } else {
        mascotText = AppLanguageService.translate("incorrect_finding");
        bubbleColor = const Color(0xFFC62828);
      }
    }

    if (showHint && !isAllCorrect) {
      mascotText = AppLanguageService.translate("finding_hint");
      bubbleColor = const Color(0xFFE65100);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset('assets/bee_mascot.png', width: 44, height: 44),
        const SizedBox(width: 12),
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ]
            ),
            child: Text(
              mascotText,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                height: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
