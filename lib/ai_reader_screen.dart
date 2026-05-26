import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'language_selection_screen.dart';
import 'services/app_language_service.dart';

class AIReaderScreen extends StatefulWidget {
  final String questionText;

  const AIReaderScreen({
    super.key,
    required this.questionText,
  });

  @override
  State<AIReaderScreen> createState() => _AIReaderScreenState();
}

class _AIReaderScreenState extends State<AIReaderScreen> {
  late TextEditingController _controller;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.questionText);
  }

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
                          AppLanguageService.translate("did_we_read_right"),
                          style: GoogleFonts.dmSerifDisplay(
                            fontSize: 32,
                            color: const Color(0xFF283593),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // OCR Status Card
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 80,
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.black12),
                                image: const DecorationImage(
                                  image: AssetImage('assets/bee_mascot_peeking.png'),
                                  fit: BoxFit.cover,
                                  opacity: 0.3,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE0F2F1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.check, color: Color(0xFF00897B), size: 10),
                                          const SizedBox(width: 2),
                                          Text(
                                            "99%",
                                            style: GoogleFonts.inter(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFF00897B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLanguageService.translate("cikgu_bee_says"),
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFFE65100),
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  RichText(
                                    text: TextSpan(
                                      style: GoogleFonts.inter(color: Colors.black87, fontSize: 14, height: 1.5),
                                      children: [
                                        TextSpan(text: AppLanguageService.translate("cikgu_bee_ocr_tip")),
                                        TextSpan(
                                          text: AppLanguageService.translate("tap_edit"),
                                          style: const TextStyle(
                                            backgroundColor: Color(0xFFFFF9C4),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        TextSpan(text: AppLanguageService.translate("missing_word_tip")),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        // Text Editor Box
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    AppLanguageService.translate("scanned_text_label"),
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[400],
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _isEditing ? const Color(0xFFFFF3E0) : const Color(0xFFEDE7F6),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          _isEditing ? Icons.edit : Icons.auto_awesome,
                                          color: _isEditing ? const Color(0xFFF4511E) : const Color(0xFF5C6BC0),
                                          size: 12,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          _isEditing
                                              ? AppLanguageService.translate("editing_mode")
                                              : AppLanguageService.translate("auto_scanned"),
                                          style: GoogleFonts.inter(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: _isEditing ? const Color(0xFFF4511E) : const Color(0xFF5C6BC0),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _isEditing
                                  ? TextField(
                                      controller: _controller,
                                      maxLines: null,
                                      style: GoogleFonts.inter(
                                        fontSize: 18,
                                        color: Colors.black87,
                                        height: 1.6,
                                      ),
                                      decoration: InputDecoration(
                                        border: InputBorder.none,
                                        hintText: AppLanguageService.translate("enter_problem_hint"),
                                      ),
                                      autofocus: true,
                                    )
                                  : Text(
                                      _controller.text,
                                      style: GoogleFonts.inter(
                                        fontSize: 18,
                                        color: Colors.black87,
                                        height: 1.6,
                                      ),
                                    ),
                              const SizedBox(height: 32),
                              Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.pop(context); // Go back and pick again
                                      },
                                      child: _buildSmallButton(
                                        icon: Icons.refresh,
                                        label: AppLanguageService.translate("retake"),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _isEditing = !_isEditing;
                                        });
                                      },
                                      child: _buildSmallButton(
                                        icon: _isEditing ? Icons.check : Icons.edit_outlined,
                                        label: _isEditing
                                            ? AppLanguageService.translate("done_editing")
                                            : AppLanguageService.translate("edit_text"),
                                        isActive: _isEditing,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
                // Bottom Action
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _controller.text.trim().isEmpty
                          ? null
                          : () {
                              // Save in case they are still in edit mode
                              setState(() {
                                _isEditing = false;
                              });
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LanguageSelectionScreen(
                                    questionText: _controller.text,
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
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSmallButton({
    required IconData icon,
    required String label,
    bool isActive = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFFFF3E0) : const Color(0xFFF1EDE1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? const Color(0xFFFFB74D) : Colors.transparent,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: isActive ? const Color(0xFFF4511E) : Colors.black87),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: isActive ? const Color(0xFFF4511E) : Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}
