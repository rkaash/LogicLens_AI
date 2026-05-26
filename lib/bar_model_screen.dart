import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logiclens_ai/models/solve_question_response.dart';
import 'package:logiclens_ai/models/question_analysis_model.dart';
import 'package:logiclens_ai/home_screen.dart';
import 'package:logiclens_ai/services/app_language_service.dart';

class BracketPainter extends CustomPainter {
  final Color color;
  BracketPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final w = size.width;
    final h = size.height;

    // Draw left half curve of a brace pointing down
    path.moveTo(0, 0);
    path.quadraticBezierTo(0, h * 0.35, w * 0.15, h * 0.35);
    path.lineTo(w * 0.35, h * 0.35);
    path.quadraticBezierTo(w * 0.5, h * 0.35, w * 0.5, h);

    // Draw right half curve
    path.moveTo(w, 0);
    path.quadraticBezierTo(w, h * 0.35, w * 0.85, h * 0.35);
    path.lineTo(w * 0.65, h * 0.35);
    path.quadraticBezierTo(w * 0.5, h * 0.35, w * 0.5, h);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BarModelScreen extends StatefulWidget {
  final SolveQuestionResponse solveResponse;
  final String langCode;

  const BarModelScreen({
    super.key,
    required this.solveResponse,
    required this.langCode,
  });

  @override
  State<BarModelScreen> createState() => _BarModelScreenState();
}

class _BarModelScreenState extends State<BarModelScreen> with SingleTickerProviderStateMixin {
  String get activeLang => widget.langCode;

  late BarModelData barModel;
  late List<String> numberPool;
  late Map<String, String> droppedValues; // key format: "barIndex_segmentIndex"
  
  bool allSegmentsFilled = false;
  int? selectedCalculationOption;
  bool isCalculationChecked = false;
  bool isCalculationCorrect = false;
  late List<String> calculationOptions;

  // New Drag and Drop Equation variables
  String? userOperator;
  String? userResult;
  late String equationNum1;
  late String equationNum2;
  late String equationOp;
  late String equationResult;
  late List<String> equationNumberPool;

  late AnimationController _celebrationController;
  late List<PointParticle> particles;

  void _handleLanguageChange() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    AppLanguageService.currentLanguage.removeListener(_handleLanguageChange);
    _celebrationController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    AppLanguageService.currentLanguage.addListener(_handleLanguageChange);
    barModel = widget.solveResponse.analysis.barModel;
    _initializeGame();

    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _celebrationController.addListener(() {
      setState(() {
        for (var p in particles) {
          p.position += p.velocity;
          p.velocity = Offset(p.velocity.dx * 0.98, p.velocity.dy * 0.98 + 0.35); // Gravity
        }
      });
    });

    _celebrationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _regenerateParticles();
        _celebrationController.forward(from: 0.0);
      }
    });

    particles = [];
  }

  void _initializeGame() {
    numberPool = [];
    droppedValues = {};

    // 1. Gather all empty segment values to populate the pool
    for (int b = 0; b < barModel.bars.length; b++) {
      final bar = barModel.bars[b];
      for (int s = 0; s < bar.segments.length; s++) {
        final seg = bar.segments[s];
        if (seg.isEmpty) {
          numberPool.add(seg.value);
        }
      }
    }

    // 2. Add two plausible distractors to the pool to keep it gamified
    if (numberPool.isNotEmpty) {
      final firstVal = int.tryParse(numberPool.first) ?? 10;
      numberPool.add((firstVal + 5).toString());
      numberPool.add((max(5, firstVal - 5)).toString());
    } else {
      numberPool.addAll(["25", "35"]);
    }

    // Shuffle pool
    numberPool.shuffle();

    // 3. Prepare calculation multiple choice options
    final correctValue = barModel.comparison.value;
    final correctInt = int.tryParse(correctValue) ?? 60;
    calculationOptions = [
      correctValue,
      (correctInt - 10).clamp(5, 999).toString(),
      (correctInt + 15).toString(),
    ];
    calculationOptions.shuffle();

    // 4. Initialize Drag and Drop Equation Builder fields
    userOperator = null;
    userResult = null;

    String expr = barModel.solution.expression.trim();
    // Split expression by non-digits
    List<String> exprNums = expr.split(RegExp(r'\D+')).where((s) => s.isNotEmpty).toList();
    equationNum1 = exprNums.isNotEmpty ? exprNums[0] : "60";
    equationNum2 = exprNums.length > 1 ? exprNums[1] : "18";

    equationOp = "-";
    if (expr.contains("+")) equationOp = "+";
    if (expr.contains("-")) equationOp = "-";
    if (expr.contains("x") || expr.contains("×") || expr.contains("*")) equationOp = "×";
    if (expr.contains("/") || expr.contains("÷")) equationOp = "÷";

    equationResult = barModel.solution.result.trim();

    // Prepare numbers pool for equation drag and drop
    int correctResInt = int.tryParse(equationResult) ?? 42;
    List<String> pool = [
      equationResult,
      (correctResInt + 15).toString(),
      (correctResInt - 10).clamp(5, 999).toString(),
      ((correctResInt + 5) * 2).toString(),
      (correctResInt + 20).toString(),
    ];
    pool.shuffle();
    equationNumberPool = pool;
  }



  void _triggerCelebration() {
    _regenerateParticles();
    _celebrationController.forward(from: 0.0);
  }

  void _regenerateParticles() {
    final random = Random();
    final size = MediaQuery.of(context).size;
    final centerX = size.width / 2;
    final centerY = size.height * 0.32; // Est. vertical center of the bouncing Bee mascot

    particles = List.generate(65, (index) {
      return PointParticle(
        color: Colors.primaries[random.nextInt(Colors.primaries.length)],
        position: Offset(
          centerX + (random.nextDouble() - 0.5) * 50, // Burst from within the bee avatar circle
          centerY + (random.nextDouble() - 0.5) * 50,
        ),
        velocity: Offset(
          (random.nextDouble() - 0.5) * 14.0, // Wide horizontal explosion spread
          -7.0 - random.nextDouble() * 11.0,   // High upward initial blast!
        ),
        radius: random.nextDouble() * 6 + 4,
      );
    });
  }

  double _getSegmentWidth(String value, bool isEmpty) {
    if (isEmpty) return 75.0;
    final numVal = double.tryParse(value);
    if (numVal != null) {
      return (numVal * 2.2).clamp(60.0, 160.0);
    }
    return 110.0; // Default base block width
  }

  void _onSegmentDropped(int barIndex, int segmentIndex, String value) {
    final correctValue = barModel.bars[barIndex].segments[segmentIndex].value;
    if (value == correctValue) {
      setState(() {
        droppedValues["${barIndex}_$segmentIndex"] = value;
        numberPool.remove(value);

        // Check if all empty segments are now correctly filled
        bool completed = true;
        for (int b = 0; b < barModel.bars.length; b++) {
          final bar = barModel.bars[b];
          for (int s = 0; s < bar.segments.length; s++) {
            if (bar.segments[s].isEmpty && !droppedValues.containsKey("${b}_$s")) {
              completed = false;
            }
          }
        }
        allSegmentsFilled = completed;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLanguageService.translate("drop_success", AppLanguageService.currentLanguage.value)
                .replaceAll("{value}", value.toString()),
            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.green[700],
          duration: const Duration(seconds: 1),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLanguageService.translate("drop_fail", AppLanguageService.currentLanguage.value),
            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.red[700],
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }



  @override
  Widget build(BuildContext context) {
    if (isCalculationCorrect) {
      return _buildSuccessScreen();
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFF1D245A), // Solid dark blue fallback
      appBar: AppBar(
        title: Text(
          AppLanguageService.translate("draw_diagram"),
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 18),
              focusColor: Colors.transparent,
              hoverColor: Colors.transparent,
              highlightColor: Colors.transparent,
              splashColor: Colors.transparent,
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
            child: Center(
              child: AppLanguageService.buildLanguagePicker(context),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2E3B8E),
              Color(0xFF1D245A),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Background Custom Paint particles for celebration
            if (_celebrationController.isAnimating)
              CustomPaint(
                painter: ParticlePainter(particles: particles),
                child: Container(),
              ),
            
            SafeArea(
              child: Column(
                children: [
                  // Step Progress Indicator
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                    child: Row(
                      children: [
                        Text(
                          AppLanguageService.translate("step_6_6"),
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFFFD54F), // High contrast warm golden amber
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0.0, end: 1.0),
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.easeOutCubic,
                              builder: (context, val, child) {
                                return LinearProgressIndicator(
                                  value: val,
                                  backgroundColor: Colors.white24,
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

                  // Teacher Bee Mascot Header
                  _buildMascotHeader(),

                  // Recall the Question Widget
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                    child: QuestionRecallWidget(
                      question: widget.solveResponse.translations.getByCode(activeLang),
                    ),
                  ),

                  // Interactive Bar Model Canvas
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.12),
                            width: 1,
                          ),
                        ),
                        color: Colors.white.withValues(alpha: 0.08), // Translucent premium card
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Visual Diagram Model",
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 30),

                            // Render comparative horizontal bars
                            ...List.generate(barModel.bars.length, (bIndex) {
                              final bar = barModel.bars[bIndex];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 24.0),
                                child: Column(
                                  children: [
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        // Label
                                        SizedBox(
                                          width: 90,
                                          child: Text(
                                            AppLanguageService.translateDynamicAnalysis(bar.label, activeLang),
                                            style: GoogleFonts.inter(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: Colors.white.withValues(alpha: 0.9),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        // Segments horizontal list
                                        Expanded(
                                          child: Wrap(
                                            spacing: 4,
                                            runSpacing: 8,
                                            crossAxisAlignment: WrapCrossAlignment.start,
                                            children: List.generate(bar.segments.length, (sIndex) {
                                              final segment = bar.segments[sIndex];
                                              final key = "${bIndex}_$sIndex";
                                              final isDropped = droppedValues.containsKey(key);

                                              if (segment.isEmpty) {
                                                final segmentWidth = _getSegmentWidth(segment.value, !isDropped);
                                                final dragTargetWidget = DragTarget<String>(
                                                  onWillAcceptWithDetails: (details) => true,
                                                  onAcceptWithDetails: (details) => _onSegmentDropped(bIndex, sIndex, details.data),
                                                  builder: (context, candidateData, rejectedData) {
                                                    final isHovered = candidateData.isNotEmpty;
                                                    return Container(
                                                      height: 46,
                                                      width: segmentWidth,
                                                      decoration: BoxDecoration(
                                                        color: isDropped
                                                            ? const Color(0xFF26A69A).withValues(alpha: 0.2)
                                                            : (isHovered ? Colors.white.withValues(alpha: 0.25) : Colors.white.withValues(alpha: 0.08)),
                                                        borderRadius: BorderRadius.circular(8),
                                                        border: Border.all(
                                                          color: isDropped
                                                              ? const Color(0xFF26A69A)
                                                              : (isHovered ? Colors.white : Colors.white.withValues(alpha: 0.3)),
                                                          width: 2,
                                                        ),
                                                      ),
                                                      child: Center(
                                                        child: isDropped
                                                            ? Text(
                                                                droppedValues[key]!,
                                                                style: GoogleFonts.inter(
                                                                  fontWeight: FontWeight.bold,
                                                                  color: Colors.white,
                                                                  fontSize: 15,
                                                                ),
                                                              )
                                                            : Icon(
                                                                Icons.file_download,
                                                                color: isHovered ? Colors.white : Colors.white.withValues(alpha: 0.5),
                                                                size: 20,
                                                              ),
                                                      ),
                                                    );
                                                  },
                                                );

                                                return Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                  children: [
                                                    dragTargetWidget,
                                                    const SizedBox(height: 5),
                                                    CustomPaint(
                                                      size: Size(max(40.0, segmentWidth - 14), 12),
                                                      painter: BracketPainter(color: Colors.white.withValues(alpha: 0.6)),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      isDropped ? droppedValues[key]! : "?",
                                                      style: GoogleFonts.inter(
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.w900,
                                                        color: const Color(0xFFFFD54F), // Amber yellow
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              } else {
                                                // Default static block
                                                final isBaseBlock = segment.value.isEmpty || segment.value == "base" || sIndex == 0;
                                                final isTargetSegment = bIndex == barModel.comparison.targetBarIndex &&
                                                    barModel.comparison.targetSegmentIndices.contains(sIndex);

                                                Color blockBg;
                                                Color borderCol;
                                                Color textCol;

                                                if (isTargetSegment) {
                                                  blockBg = const Color(0xFF26A69A); // vibrant green/teal
                                                  borderCol = const Color(0xFF00897B);
                                                  textCol = Colors.white;
                                                } else if (isBaseBlock) {
                                                  blockBg = const Color(0xFFFFD54F); // textbook warm yellow
                                                  borderCol = const Color(0xFFFFCA28);
                                                  textCol = const Color(0xFF3E2723);
                                                } else {
                                                  blockBg = const Color(0xFFFF7043); // textbook orange
                                                  borderCol = const Color(0xFFF4511E);
                                                  textCol = Colors.white;
                                                }

                                                return Container(
                                                  height: 46,
                                                  width: _getSegmentWidth(segment.value, false),
                                                  decoration: BoxDecoration(
                                                    color: blockBg,
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(
                                                      color: borderCol,
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                  child: Center(
                                                    child: FittedBox(
                                                      child: Text(
                                                        isBaseBlock ? (segment.value == "base" ? "" : AppLanguageService.translateDynamicAnalysis(segment.value, activeLang)) : AppLanguageService.translateDynamicAnalysis(segment.value, activeLang),
                                                        style: GoogleFonts.inter(
                                                          fontWeight: FontWeight.bold,
                                                          color: textCol,
                                                          fontSize: 14,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              }
                                            }),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }),

                            const SizedBox(height: 20),

                            // Challenge Action block
                            if (!allSegmentsFilled)
                              _buildDragNumberPool()
                            else
                              _buildBracketCalculationQuiz(),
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
}

  Widget _buildMascotHeader() {
    String headerMsg = AppLanguageService.translate("draw_diagram_desc");

    if (allSegmentsFilled) {
      if (isCalculationCorrect) {
        headerMsg = AppLanguageService.translate("diagram_celebration");
      } else {
        headerMsg = AppLanguageService.translate("bracket_value_input");
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Row(
        children: [
          // Animated Bee Avatar
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFFEB3B),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFEB3B).withValues(alpha: 0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: const Center(
              child: Text("🐝", style: TextStyle(fontSize: 32)),
            ),
          ),
          const SizedBox(width: 14),
          // Dynamic dialog bubble
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: Text(
                headerMsg,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.95),
                  height: 1.35,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDragNumberPool() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.grid_view, size: 18, color: Color(0xFFE65100)),
            const SizedBox(width: 8),
            Text(
              AppLanguageService.translate("pool_numbers"),
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFE65100),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: BoxDecoration(
              color: isDark ? Colors.black12 : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade200),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: numberPool.map((number) {
                return Draggable<String>(
                  data: number,
                  feedback: Material(
                    color: Colors.transparent,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB74D),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Text(
                        number,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF5D4037),
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  childWhenDragging: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      number,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        color: Colors.transparent,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD54F),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: Text(
                      number,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF5D4037),
                        fontSize: 16,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPoolItem(String val, bool isFeedback) {
    final isOp = ["+", "-", "×", "÷"].contains(val);
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: isOp ? const Color(0xFFFFD54F) : const Color(0xFFFFECEB),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isFeedback ? 0.25 : 0.05),
              blurRadius: isFeedback ? 8 : 2,
              offset: Offset(0, isFeedback ? 4 : 1),
            )
          ],
          border: Border.all(
            color: isOp ? const Color(0xFFFFB300) : const Color(0xFFFFAB91),
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            val,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isOp ? const Color(0xFF5D4037) : const Color(0xFFC62828),
            ),
          ),
        ),
      ),
    );
  }

  void _submitEquationAnswer() {
    if (userOperator == null || userResult == null) return;

    final bool opCorrect = (userOperator == equationOp);
    final bool resCorrect = (userResult == equationResult);

    if (opCorrect && resCorrect) {
      setState(() {
        isCalculationChecked = true;
        isCalculationCorrect = true;
      });
      _triggerCelebration();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLanguageService.translate("equation_success", AppLanguageService.currentLanguage.value),
            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.green[700],
        ),
      );
    } else {
      setState(() {
        isCalculationChecked = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLanguageService.translate("equation_fail", AppLanguageService.currentLanguage.value),
            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.red[700],
        ),
      );
    }
  }

  Widget _buildBracketCalculationQuiz() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 32),
        Text(
          AppLanguageService.translate("bracket_value_input"),
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.white.withValues(alpha: 0.95),
          ),
        ),
        const SizedBox(height: 18),

        // Display Drag & Drop Equation Row
        Center(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Slot 1: Number 1
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2D2D2D) : const Color(0xFF3F51B5),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                  child: Center(
                    child: Text(
                      equationNum1,
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Slot 2: Operator Slot (DragTarget)
                DragTarget<String>(
                  onWillAcceptWithDetails: (details) => ["+", "-", "×", "÷"].contains(details.data),
                  onAcceptWithDetails: (details) {
                    setState(() {
                      userOperator = details.data;
                      isCalculationChecked = false; // Reset warning on new drop
                    });
                  },
                  builder: (context, candidateData, rejectedData) {
                    final isHovered = candidateData.isNotEmpty;
                    final hasVal = userOperator != null;
                    return Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: hasVal 
                            ? const Color(0xFFFFD54F) 
                            : (isHovered ? const Color(0xFFE8EAF6) : (isDark ? const Color(0xFF2D2D2D) : Colors.black.withValues(alpha: 0.03))),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: hasVal 
                              ? const Color(0xFFFFB300) 
                              : (isHovered ? const Color(0xFF3F51B5) : (isDark ? Colors.white24 : Colors.grey.shade300)),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          hasVal ? userOperator! : "?",
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: hasVal ? const Color(0xFF5D4037) : Colors.grey,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),

                // Slot 3: Number 2
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2D2D2D) : const Color(0xFF3F51B5),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                  child: Center(
                    child: Text(
                      equationNum2,
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Operator: Equal Sign
                Text(
                  "=",
                  style: GoogleFonts.inter(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),

                // Slot 4: Result Slot (DragTarget)
                DragTarget<String>(
                  onWillAcceptWithDetails: (details) => !["+", "-", "×", "÷"].contains(details.data),
                  onAcceptWithDetails: (details) {
                    setState(() {
                      userResult = details.data;
                      isCalculationChecked = false; // Reset warning on new drop
                    });
                  },
                  builder: (context, candidateData, rejectedData) {
                    final isHovered = candidateData.isNotEmpty;
                    final hasVal = userResult != null;
                    return Container(
                      width: 68,
                      height: 58,
                      decoration: BoxDecoration(
                        color: hasVal 
                            ? const Color(0xFFFFECEB) 
                            : (isHovered ? const Color(0xFFE8EAF6) : (isDark ? const Color(0xFF2D2D2D) : Colors.black.withValues(alpha: 0.03))),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: hasVal 
                              ? const Color(0xFFFFAB91) 
                              : (isHovered ? const Color(0xFF3F51B5) : (isDark ? Colors.white24 : Colors.grey.shade300)),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          hasVal ? userResult! : "?",
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: hasVal ? const Color(0xFFC62828) : Colors.grey,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Cikgu Bee helpful dialog feedback if they checked and got it wrong
        if (isCalculationChecked && !isCalculationCorrect)
          Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFFCDD2)),
              ),
              child: Row(
                children: [
                  const Text("🐝", style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppLanguageService.translate("formula_incorrect"),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFC62828),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Instruction Text & Left Badge
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                AppLanguageService.translate("drag_op_number"),
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white.withValues(alpha: 0.7),
                  letterSpacing: 1.0,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFECEB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "${(userOperator == null ? 1 : 0) + (userResult == null ? 1 : 0)} ${AppLanguageService.translate("left")}",
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFC62828),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // OPERATORS title and row
        Text(
          AppLanguageService.translate("operators"),
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.white.withValues(alpha: 0.75),
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: ["+", "-", "×", "÷"].map((op) {
            final isUsed = userOperator == op;
            return Draggable<String>(
              data: op,
              feedback: _buildPoolItem(op, true),
              childWhenDragging: Opacity(
                opacity: 0.4,
                child: _buildPoolItem(op, false),
              ),
              child: isUsed
                  ? Opacity(opacity: 0.3, child: _buildPoolItem(op, false))
                  : _buildPoolItem(op, false),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),

        // NUMBERS title and row
        Text(
          AppLanguageService.translate("numbers"),
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.white.withValues(alpha: 0.75),
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: equationNumberPool.map((numberStr) {
            final isUsed = userResult == numberStr;
            return Draggable<String>(
              data: numberStr,
              feedback: _buildPoolItem(numberStr, true),
              childWhenDragging: Opacity(
                opacity: 0.4,
                child: _buildPoolItem(numberStr, false),
              ),
              child: isUsed
                  ? Opacity(opacity: 0.3, child: _buildPoolItem(numberStr, false))
                  : _buildPoolItem(numberStr, false),
            );
          }).toList(),
        ),

        const SizedBox(height: 32),

        // Submit Button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: (userOperator != null && userResult != null) ? _submitEquationAnswer : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7A45), // Vibrant Orange matching the success pill button
              disabledBackgroundColor: Colors.white.withValues(alpha: 0.08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26), // Smooth premium pill button
              ),
              elevation: (userOperator != null && userResult != null) ? 4 : 0,
              shadowColor: Colors.black26,
            ),
            child: Text(
              AppLanguageService.translate("submit_answer"),
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w900,
                fontSize: 16,
                color: (userOperator != null && userResult != null) ? Colors.white : Colors.white.withValues(alpha: 0.3),
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessScreen() {
    final solution = barModel.solution;

    return Scaffold(
      backgroundColor: const Color(0xFF1B8A5A), // Solid premium forest green
      body: Stack(
        children: [
          // Background confetti particles
          if (_celebrationController.isAnimating || particles.isNotEmpty)
            CustomPaint(
              painter: ParticlePainter(particles: particles),
              child: Container(),
            ),
          SafeArea(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutBack,
              builder: (context, animValue, child) {
                return Opacity(
                  opacity: animValue.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 0.85 + (animValue * 0.15),
                    child: child,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    // Progress Indicator or Done Step Badge
                    Text(
                      AppLanguageService.translate("question_completed"),
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: Colors.white.withValues(alpha: 0.7),
                        letterSpacing: 1.5,
                      ),
                    ),
                    const Spacer(),

                    // Animated Bouncing mascot container
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.0, end: 1.0),
                      duration: const Duration(seconds: 2),
                      curve: Curves.elasticOut,
                      builder: (context, scale, child) {
                        return Transform.scale(
                          scale: scale,
                          child: child,
                        );
                      },
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFEB3B),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            )
                          ],
                        ),
                        child: Center(
                          child: ClipOval(
                            child: Image.asset(
                              'assets/bee_mascot.png',
                              width: 110,
                              height: 110,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Serif Display "You got it!" title
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        AppLanguageService.translate("you_got_it"),
                        style: GoogleFonts.dmSerifDisplay(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Explanation Subtitle sentence
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        "${solution.expression} = ${solution.result}. ${AppLanguageService.translate("use_bar_pro")}",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          color: Colors.white.withValues(alpha: 0.95),
                          height: 1.45,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Performance Stats Cards row
                    Row(
                      children: [
                        Expanded(
                          child: _buildPerformanceStatCard(
                            icon: Icons.star,
                            iconColor: const Color(0xFFFFCA28),
                            value: "3 / 3",
                            label: AppLanguageService.translate("stars"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildPerformanceStatCard(
                            icon: Icons.flash_on,
                            iconColor: const Color(0xFFFFB74D),
                            value: "+ 20",
                            label: AppLanguageService.translate("xp"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildPerformanceStatCard(
                            icon: Icons.local_fire_department,
                            iconColor: const Color(0xFFFF7043),
                            value: "8 d",
                            label: AppLanguageService.translate("streak"),
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Main Action Orange Pill button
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
                          backgroundColor: const Color(0xFFFF7A45), // Vibrant orange
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28), // Pill shaped
                          ),
                          elevation: 4,
                          shadowColor: Colors.black26,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              AppLanguageService.translate("next_question"),
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Secondary text button
                    GestureDetector(
                      onTap: () {
                        // Reset the level so user can replay the method
                        setState(() {
                          _celebrationController.stop();
                          particles.clear();
                          
                          droppedValues.clear();
                          allSegmentsFilled = false;
                          userOperator = null;
                          userResult = null;
                          isCalculationChecked = false;
                          isCalculationCorrect = false;
                          _initializeGame(); // Regenerate pools and distractor numbers cleanly!
                        });
                      },
                      child: Text(
                        AppLanguageService.translate("replay_method"),
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white.withValues(alpha: 0.8),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceStatCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// CELEBRATION CONFETTI PARTICLE CLASSES AND PAINTERS
// ----------------------------------------------------

class PointParticle {
  Color color;
  Offset position;
  Offset velocity;
  double radius;

  PointParticle({
    required this.color,
    required this.position,
    required this.velocity,
    required this.radius,
  });
}

class ParticlePainter extends CustomPainter {
  final List<PointParticle> particles;
  ParticlePainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var p in particles) {
      paint.color = p.color;
      canvas.drawCircle(p.position, p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class QuestionRecallWidget extends StatefulWidget {
  final String question;
  const QuestionRecallWidget({required this.question, super.key});

  @override
  State<QuestionRecallWidget> createState() => _QuestionRecallWidgetState();
}

class _QuestionRecallWidgetState extends State<QuestionRecallWidget> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
      ),
      color: Colors.white.withValues(alpha: 0.08),
      child: Column(
        children: [
          ListTile(
            dense: true,
            title: Text(
              AppLanguageService.translate("recall_question"),
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
            trailing: Icon(
              _expanded ? Icons.expand_less : Icons.expand_more,
              color: Colors.white,
              size: 20,
            ),
            onTap: () {
              setState(() {
                _expanded = !_expanded;
              });
            },
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
              child: Text(
                widget.question,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.8),
                  height: 1.4,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
