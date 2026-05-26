import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/solve_question_response.dart';
import 'models/question_analysis_model.dart';
import 'understand_missing_screen.dart';
import 'services/app_language_service.dart';

class UnderstandGivenScreen extends StatefulWidget {
  final SolveQuestionResponse solveResponse;
  final String langCode;

  const UnderstandGivenScreen({
    super.key,
    required this.solveResponse,
    required this.langCode,
  });

  @override
  State<UnderstandGivenScreen> createState() => _UnderstandGivenScreenState();
}

class _UnderstandGivenScreenState extends State<UnderstandGivenScreen> {
  late List<GivenFact> givens;
  Map<int, String?> droppedValues = {};
  List<String> availableValues = [];
  int? hoveredIndex;
  bool isAllCorrect = false;
  String? alertMessage;
  bool isAlertSuccess = true;

  @override
  void initState() {
    super.initState();
    givens = widget.solveResponse.analysis.given;
    _initializeAvailableValues();
  }

  void _initializeAvailableValues() {
    final correctValues = givens.map((g) => g.value).toList();
    availableValues = _generateAvailableValues(correctValues);
  }

  void _resetGame() {
    setState(() {
      droppedValues.clear();
      isAllCorrect = false;
      alertMessage = null;
      hoveredIndex = null;
      _initializeAvailableValues();
    });
  }

  List<String> _generateAvailableValues(List<String> correctValues) {
    final pool = Set<String>.from(correctValues);
    final random = Random();
    
    // Attempt to parse existing correct values as numbers to create smart distractors
    final numericValues = correctValues
        .map((v) => double.tryParse(v) ?? int.tryParse(v)?.toDouble())
        .whereType<double>()
        .toList();
        
    if (numericValues.isNotEmpty) {
      // Create some smart distractors based on the correct numbers
      while (pool.length < correctValues.length + 2) {
        final base = numericValues[random.nextInt(numericValues.length)];
        final distractorType = random.nextInt(4);
        double distractor;
        if (distractorType == 0) {
          distractor = base + (random.nextBool() ? 10 : -10);
        } else if (distractorType == 1) {
          distractor = base + (random.nextBool() ? 5 : -5);
        } else if (distractorType == 2) {
          distractor = base + (random.nextBool() ? 15 : -15);
        } else {
          distractor = (base * (random.nextBool() ? 2 : 0.5)).roundToDouble();
        }
        
        if (distractor > 0) {
          final distStr = distractor % 1 == 0 ? distractor.toInt().toString() : distractor.toStringAsFixed(1);
          pool.add(distStr);
        }
      }
    }
    
    // Fallback simple distractors
    final fallbackDistractors = ["10", "15", "20", "30", "40", "50", "12", "8", "25", "35"];
    fallbackDistractors.shuffle(random);
    for (final fallback in fallbackDistractors) {
      if (pool.length >= correctValues.length + 2) break;
      pool.add(fallback);
    }
    
    return pool.toList()..shuffle(random);
  }

  void _checkAllCorrect() {
    bool allMatched = true;
    for (int i = 0; i < givens.length; i++) {
      if (droppedValues[i] != givens[i].value) {
        allMatched = false;
        break;
      }
    }
    if (allMatched) {
      setState(() {
        isAllCorrect = true;
        alertMessage = AppLanguageService.translate("well_done_all_givens");
        isAlertSuccess = true;
      });
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Success",
      transitionDuration: const Duration(milliseconds: 400),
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
                      AppLanguageService.translate("well_done_all_givens"),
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
                              builder: (context) => UnderstandMissingScreen(
                                solveResponse: widget.solveResponse,
                                langCode: widget.langCode,
                              ),
                            ),
                          ).then((_) {
                            _resetGame(); // Reset board if they ever navigate back!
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
                                AppLanguageService.translate("next_whats_missing"),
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

    // Dynamically extract some numbers/words from the question for child-friendly decoration chips
    final wordList = questionText
        .split(' ')
        .map((w) => w.replaceAll(RegExp(r'[.,\/#!$%\^&\*;:{}=\-_`~()]'), ''))
        .where((w) => w.length > 3 && !['what', 'each', 'from', 'then', 'they', 'with', 'does'].contains(w.toLowerCase()))
        .take(6)
        .toList();

    int matchedCount = droppedValues.values.where((v) => v != null).length;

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
              AppLanguageService.translate("step_3_5"),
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
                                  AppLanguageService.translate("step_3_5"),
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
                                      tween: Tween<double>(begin: 0.0, end: 3 / 6),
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
                           AppLanguageService.translate("whats_given"),
                           style: GoogleFonts.dmSerifDisplay(
                             fontSize: 32,
                             color: const Color(0xFF283593),
                           ),
                         ),
                         const SizedBox(height: 16),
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
                               Container(
                                 padding: const EdgeInsets.all(6),
                                 decoration: const BoxDecoration(
                                   color: Color(0xFFE8EAF6),
                                   shape: BoxShape.circle,
                                 ),
                                 child: const Text("Q", style: TextStyle(color: Color(0xFF3F51B5), fontWeight: FontWeight.bold, fontSize: 12)),
                               ),
                               const SizedBox(width: 12),
                               Expanded(
                                 child: Text(
                                   questionText,
                                   style: GoogleFonts.inter(
                                     color: Colors.grey[700],
                                     fontSize: 14,
                                     height: 1.4,
                                   ),
                                 ),
                               ),
                             ],
                           ),
                         ),
                         const SizedBox(height: 20),
                         
                         // Drag instructions and interactive notification banner
                         if (alertMessage != null)
                           Container(
                             width: double.infinity,
                             margin: const EdgeInsets.only(bottom: 16),
                             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                             decoration: BoxDecoration(
                               color: isAlertSuccess ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                               borderRadius: BorderRadius.circular(12),
                               border: Border.all(color: isAlertSuccess ? Colors.green[300]! : Colors.red[300]!),
                             ),
                             child: Row(
                               children: [
                                 Text(isAlertSuccess ? "🎉 " : "💡 ", style: const TextStyle(fontSize: 18)),
                                 Expanded(
                                   child: Text(
                                     alertMessage!,
                                     style: GoogleFonts.inter(
                                       fontSize: 13,
                                       fontWeight: FontWeight.bold,
                                       color: isAlertSuccess ? Colors.green[800] : Colors.red[800],
                                     ),
                                   ),
                                 ),
                               ],
                             ),
                           )
                         else
                           Padding(
                             padding: const EdgeInsets.only(bottom: 16.0),
                             child: Text(
                               AppLanguageService.translate("drag_facts_desc"),
                               style: GoogleFonts.inter(
                                 fontSize: 14,
                                 color: const Color(0xFF3F51B5),
                                 fontWeight: FontWeight.bold,
                               ),
                             ),
                           ),

                         // Drag Slots Container
                         Container(
                           width: double.infinity,
                           decoration: BoxDecoration(
                             color: Colors.white.withValues(alpha: 0.8),
                             borderRadius: BorderRadius.circular(20),
                             border: Border.all(color: Colors.grey[300]!),
                             boxShadow: [
                               BoxShadow(
                                 color: Colors.black.withValues(alpha: 0.03),
                                 blurRadius: 10,
                                 offset: const Offset(0, 4),
                               )
                             ]
                           ),
                           padding: const EdgeInsets.all(16),
                           child: Column(
                             children: List.generate(givens.length, (index) {
                               final factObj = givens[index];
                               return _buildDragSlotRow(index, factObj);
                             }),
                           ),
                         ),
                         
                         const SizedBox(height: 20),
                         
                         // Draggable pool of choices
                         if (availableValues.isNotEmpty) ...[
                           Center(
                             child: Container(
                               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                               decoration: BoxDecoration(
                                 color: const Color(0xFFFFF8E1),
                                 borderRadius: BorderRadius.circular(16),
                                 border: Border.all(color: const Color(0xFFFFD54F)),
                               ),
                               child: Wrap(
                                 spacing: 12,
                                 runSpacing: 12,
                                 alignment: WrapAlignment.center,
                                 children: availableValues.map((val) {
                                   return Draggable<String>(
                                     data: val,
                                     feedback: Material(
                                       color: Colors.transparent,
                                       child: _buildChoiceChip(val, isFeedback: true),
                                     ),
                                     childWhenDragging: Opacity(
                                       opacity: 0.4,
                                       child: _buildChoiceChip(val),
                                     ),
                                     child: _buildChoiceChip(val),
                                   );
                                 }).toList(),
                               ),
                             ),
                           ),
                         ],

                         const SizedBox(height: 24),
                         Row(
                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                           children: [
                             Text(
                               AppLanguageService.translate("your_givens"),
                               style: GoogleFonts.inter(
                                 fontSize: 12,
                                 fontWeight: FontWeight.bold,
                                 color: Colors.grey[400],
                                 letterSpacing: 1.2,
                               ),
                             ),
                             Container(
                               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                               decoration: BoxDecoration(
                                 color: isAllCorrect ? const Color(0xFFE8F5E9) : const Color(0xFFE0F2F1),
                                 borderRadius: BorderRadius.circular(10),
                               ),
                               child: Text(
                                 "$matchedCount / ${givens.length} ${isAllCorrect ? '\u2713' : ''}",
                                 style: GoogleFonts.inter(
                                   fontSize: 11,
                                   fontWeight: FontWeight.bold,
                                   color: isAllCorrect ? Colors.green[800] : const Color(0xFF00897B),
                                 ),
                               ),
                             ),
                           ],
                         ),
                         const SizedBox(height: 24),
                         Text(
                           AppLanguageService.translate("key_words_found"),
                           style: GoogleFonts.inter(
                             fontSize: 12,
                             fontWeight: FontWeight.bold,
                             color: Colors.grey[400],
                             letterSpacing: 1.2,
                           ),
                         ),
                         const SizedBox(height: 12),
                         Wrap(
                           spacing: 8,
                           runSpacing: 8,
                           children: wordList.map((w) => _buildWordChip(w)).toList(),
                         ),
                         const SizedBox(height: 32),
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

  Widget _buildChoiceChip(String val, {bool isFeedback = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF3F51B5),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isFeedback
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 8),
                )
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                )
              ],
      ),
      child: Text(
        val,
        style: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildDragSlotRow(int index, GivenFact factObj) {
    final droppedVal = droppedValues[index];
    final isMatched = droppedVal != null;
    final isHovered = hoveredIndex == index;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isMatched
            ? const Color(0xFFFFF9C4) // Match success soft color
            : isHovered
                ? const Color(0xFFE8EAF6) // Hover feedback
                : const Color(0xFFFAF9F6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMatched
              ? const Color(0xFFFFD54F)
              : isHovered
                  ? const Color(0xFF3F51B5)
                  : Colors.grey[200]!,
          width: isHovered ? 2.0 : 1.0,
        ),
      ),
      child: Row(
        children: [
          // Left side: Fact description/question
          Expanded(
            child: Text(
              AppLanguageService.translateDynamicAnalysis(factObj.fact, widget.langCode),
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isMatched ? const Color(0xFFE65100) : Colors.grey[800],
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          // Right side: DragTarget Slot
          DragTarget<String>(
            onWillAcceptWithDetails: (details) {
              if (isMatched) return false;
              setState(() {
                hoveredIndex = index;
              });
              return true;
            },
            onLeave: (data) {
              setState(() {
                hoveredIndex = null;
              });
            },
            onAcceptWithDetails: (details) {
              setState(() {
                hoveredIndex = null;
              });
              
              if (details.data == factObj.value) {
                // Correct match!
                setState(() {
                  droppedValues[index] = details.data;
                  availableValues.remove(details.data);
                  alertMessage = AppLanguageService.translate("correct_drag");
                  isAlertSuccess = true;
                });
                _checkAllCorrect();
              } else {
                // Incorrect match
                setState(() {
                  alertMessage = AppLanguageService.translate("incorrect_drag");
                  isAlertSuccess = false;
                });
              }
            },
            builder: (context, candidateData, rejectedData) {
              if (isMatched) {
                return Container(
                  width: 70,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE65100),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        droppedVal,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.check_circle, size: 14, color: Colors.white),
                    ],
                  ),
                );
              }

              return Container(
                width: 70,
                height: 44,
                decoration: BoxDecoration(
                  color: isHovered ? const Color(0xFFC5CAE9) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isHovered ? const Color(0xFF3F51B5) : Colors.grey[300]!,
                    style: BorderStyle.solid,
                    width: isHovered ? 2 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: isHovered
                    ? const Icon(Icons.download, size: 16, color: Color(0xFF3F51B5))
                    : Text(
                        "?",
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[400],
                        ),
                      ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWordChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[600]),
      ),
    );
  }
}
