import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'ai_reader_screen.dart';
import 'type_question_screen.dart';
import 'services/api_service.dart';
import 'services/file_picker_service.dart';
import 'services/app_language_service.dart';

class QuestionInputScreen extends StatelessWidget {
  const QuestionInputScreen({super.key});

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
                  const SizedBox(height: 10),
                  Text(
                    AppLanguageService.translate("add_question"),
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 32,
                      color: const Color(0xFF283593),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLanguageService.translate("add_question_desc"),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildOptionCard(
                    context,
                    icon: Icons.camera_alt_outlined,
                    iconBg: const Color(0xFFE8EAF6),
                    iconColor: const Color(0xFF3F51B5),
                    title: AppLanguageService.translate("take_picture_title"),
                    subtitle: AppLanguageService.translate("take_picture_sub"),
                    tag: "FASTEST",
                    tagBg: const Color(0xFFE0F2F1),
                    tagColor: const Color(0xFF00897B),
                    onTap: () {
                      _showImagePickerBottomSheet(context);
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildOptionCard(
                    context,
                    icon: Icons.keyboard_alt_outlined,
                    iconBg: const Color(0xFFFFF3E0),
                    iconColor: const Color(0xFFF4511E),
                    title: AppLanguageService.translate("type_in_title"),
                    subtitle: AppLanguageService.translate("type_in_sub"),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const TypeQuestionScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                  _buildTipBox(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildOptionCard(
    BuildContext context, {
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    String? tag,
    Color? tagBg,
    Color? tagColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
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
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      if (tag != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: tagBg,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            tag,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: tagColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      color: Colors.grey[500],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward, color: Colors.grey[300]),
          ],
        ),
      ),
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
                    text: AppLanguageService.translate("tip_title"),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: AppLanguageService.translate("tip_desc")),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _processSelectedFile(BuildContext context, Future<SelectedFile?> Function() pickFn) async {
    debugPrint("=== STARTING _processSelectedFile ===");
    SelectedFile? file;
    try {
      file = await pickFn();
      debugPrint("pickFn returned file: ${file != null ? 'SUCCESS' : 'NULL (cancelled/error)'}");
      if (file != null) {
        debugPrint("File details -> Name: ${file.name}, Bytes: ${file.bytes.length}, Path: ${file.path}");
      }
    } catch (e) {
      debugPrint("EXCEPTION inside pickFn: $e");
    }

    if (file == null) {
      debugPrint("File was null, aborting flow.");
      return;
    }

    if (!context.mounted) {
      debugPrint("Context not mounted, aborting.");
      return;
    }

    // Show beautiful loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: const Color(0xFFFAF7EE),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: Lottie.asset(
                    'assets/loading_animation.json',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  AppLanguageService.translate("loading_ocr"),
                  style: GoogleFonts.dmSerifDisplay(
                    fontSize: 22,
                    color: const Color(0xFF283593),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLanguageService.translate("loading_ocr_desc"),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    try {
      debugPrint("Calling ApiService.readQuestion...");
      final ocrText = await ApiService.readQuestion(file);
      debugPrint("ApiService.readQuestion returned: '$ocrText'");
      if (!context.mounted) {
        debugPrint("Context not mounted after API call, returning.");
        return;
      }
      Navigator.pop(context); // Close loading dialog

      if (ocrText.trim().isEmpty) {
        throw Exception("No text was extracted.");
      }

      if (!context.mounted) return;
      debugPrint("Navigating to AIReaderScreen with text: '$ocrText'");
      // Navigate to AI Reader Screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AIReaderScreen(questionText: ocrText),
        ),
      );
    } catch (e) {
      debugPrint("API OCR CALL EXCEPTION: $e");
      if (!context.mounted) return;
      Navigator.pop(context); // Close loading dialog
      
      if (!context.mounted) return;
      // Show failure warning with action to type manually
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: const Color(0xFFFAF7EE),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Text(
              AppLanguageService.translate("ocr_failed"),
              style: GoogleFonts.dmSerifDisplay(
                fontSize: 24,
                color: const Color(0xFF283593),
              ),
            ),
            content: Text(
              AppLanguageService.translate("ocr_failed_desc"),
              style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[600], height: 1.4),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  AppLanguageService.translate("cancel"),
                  style: GoogleFonts.inter(color: Colors.grey[600], fontWeight: FontWeight.bold),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const TypeQuestionScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3F51B5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  AppLanguageService.translate("type_manually"),
                  style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      );
    }
  }

  void _showImagePickerBottomSheet(BuildContext parentContext) {
    showModalBottomSheet(
      context: parentContext,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return SingleChildScrollView(
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFFFAF7EE),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pull Bar indicator
                Center(
                  child: Container(
                    width: 48,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  AppLanguageService.translate("add_question_sheet"),
                  style: GoogleFonts.dmSerifDisplay(
                    fontSize: 24,
                    color: const Color(0xFF283593),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppLanguageService.translate("choose_load_method"),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),
                // Option 1: Open Camera
                _buildBottomSheetOption(
                  sheetContext,
                  icon: Icons.camera_alt_outlined,
                  iconBg: const Color(0xFFE8EAF6),
                  iconColor: const Color(0xFF3F51B5),
                  title: AppLanguageService.translate("open_camera"),
                  subtitle: AppLanguageService.translate("open_camera_sub"),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _processSelectedFile(parentContext, FilePickerService.pickFromCamera);
                  },
                ),
                const SizedBox(height: 12),
                // Option 2: Choose Photo
                _buildBottomSheetOption(
                  sheetContext,
                  icon: Icons.photo_library_outlined,
                  iconBg: const Color(0xFFFFF3E0),
                  iconColor: const Color(0xFFF4511E),
                  title: AppLanguageService.translate("choose_photo"),
                  subtitle: AppLanguageService.translate("choose_photo_sub"),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _processSelectedFile(parentContext, FilePickerService.pickFromGallery);
                  },
                ),
                const SizedBox(height: 12),
                // Option 3: Choose from File
                _buildBottomSheetOption(
                  sheetContext,
                  icon: Icons.folder_open_outlined,
                  iconBg: const Color(0xFFE0F2F1),
                  iconColor: const Color(0xFF00897B),
                  title: AppLanguageService.translate("choose_file"),
                  subtitle: AppLanguageService.translate("choose_file_sub"),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _processSelectedFile(parentContext, FilePickerService.pickFromFile);
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomSheetOption(
    BuildContext context, {
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}
