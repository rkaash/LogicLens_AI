import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'language_selection_screen.dart';
import 'services/app_language_service.dart';

class TypeQuestionScreen extends StatefulWidget {
  const TypeQuestionScreen({super.key});

  @override
  State<TypeQuestionScreen> createState() => _TypeQuestionScreenState();
}

class _TypeQuestionScreenState extends State<TypeQuestionScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLanguageService.currentLanguage,
      builder: (context, langCode, _) {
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
              AppLanguageService.translate("step_1_5"),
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
                        // Step Progress Indicator
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            children: [
                              Text(
                                AppLanguageService.translate("step_1_5"),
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
                                    tween: Tween<double>(begin: 0.0, end: 1 / 6),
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
                        const SizedBox(height: 20),
                        Text(
                          AppLanguageService.translate("type_your_question"),
                          style: GoogleFonts.dmSerifDisplay(
                            fontSize: 32,
                            color: const Color(0xFF283593),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppLanguageService.translate("type_question_help"),
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: Colors.grey[600],
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 32),
                        // Large Card Text Field Container
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    AppLanguageService.translate("your_word_problem"),
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[400],
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _controller.clear(),
                                    child: Row(
                                      children: [
                                        Icon(Icons.clear_all, size: 16, color: Colors.grey[400]),
                                        const SizedBox(width: 4),
                                        Text(
                                          AppLanguageService.translate("clear"),
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            color: Colors.grey[400],
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _controller,
                                maxLines: 6,
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  color: Colors.black87,
                                  height: 1.5,
                                ),
                                decoration: InputDecoration(
                                  hintText: AppLanguageService.translate("type_placeholder"),
                                  hintStyle: GoogleFonts.inter(
                                    color: Colors.grey[300],
                                    fontSize: 18,
                                  ),
                                  border: InputBorder.none,
                                ),
                                onChanged: (text) {
                                  setState(() {});
                                },
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF3E0),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      AppLanguageService.translate("math_focus"),
                                      style: GoogleFonts.inter(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFFF4511E),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    "${_controller.text.length} ${AppLanguageService.translate("characters")}",
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: Colors.grey[400],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                        _buildTipBox(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
                // Bottom Button
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _controller.text.trim().isEmpty
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LanguageSelectionScreen(
                                    questionText: _controller.text.trim(),
                                  ),
                                ),
                              );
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
                              AppLanguageService.translate("translate_next"),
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
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTipBox() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset('assets/bee_mascot.png', width: 40, height: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFDE7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFFF9C4)),
            ),
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.inter(color: Colors.black87, fontSize: 14, height: 1.4),
                children: [
                  TextSpan(
                    text: AppLanguageService.translate("cikgu_bee_label"),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE65100)),
                  ),
                  TextSpan(text: AppLanguageService.translate("type_question_tip")),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
