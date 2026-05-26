import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'models/solve_question_response.dart';
import 'services/api_service.dart';
import 'understand_given_screen.dart';
import 'services/app_language_service.dart';

class LanguageSelectionScreen extends StatefulWidget {
  final String questionText;

  const LanguageSelectionScreen({
    super.key,
    required this.questionText,
  });

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String selectedLang = "en"; // "en", "ms", "zh", "ta"
  late Future<SolveQuestionResponse> _solveFuture;

  @override
  void initState() {
    super.initState();
    _fetchSolution();
  }

  void _fetchSolution() {
    _solveFuture = ApiService.solveQuestion(question: widget.questionText);
  }

  @override
  Widget build(BuildContext context) {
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
              AppLanguageService.translate("step_2_5"),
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
            child: FutureBuilder<SolveQuestionResponse>(
              future: _solveFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 120,
                            height: 120,
                            child: Lottie.asset(
                              'assets/loading_animation.json',
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            AppLanguageService.translate("analyzing_translating"),
                            style: GoogleFonts.dmSerifDisplay(
                              fontSize: 24,
                              color: const Color(0xFF283593),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppLanguageService.translate("preparing_breakdown"),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.grey[600],
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 64, color: Colors.red),
                          const SizedBox(height: 24),
                          Text(
                            AppLanguageService.translate("failed_to_solve"),
                            style: GoogleFonts.dmSerifDisplay(
                              fontSize: 24,
                              color: const Color(0xFF283593),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            snapshot.error.toString().contains("Failed to parse Gemini response")
                                ? AppLanguageService.translate("gemini_format_error")
                                : "${AppLanguageService.translate("gemini_connect_error")}\n(URL: ${ApiService.baseUrl})",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[600], height: 1.4),
                          ),
                          const SizedBox(height: 32),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.dns, color: Color(0xFF3F51B5)),
                            label: Text(
                              "Change Server IP / Port",
                              style: GoogleFonts.inter(color: const Color(0xFF3F51B5), fontWeight: FontWeight.bold),
                            ),
                            onPressed: () {
                              _showServerSettingsDialog(context);
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF3F51B5), width: 2),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _fetchSolution();
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3F51B5),
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: Text(
                              AppLanguageService.translate("retry_solving"),
                              style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final solveResponse = snapshot.data!;
                final translatedText = solveResponse.translations.getByCode(selectedLang);

                return Column(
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
                                    AppLanguageService.translate("step_2_5"),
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
                                        tween: Tween<double>(begin: 0.0, end: 2 / 6),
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
                              AppLanguageService.translate("read_in_your_lang"),
                              style: GoogleFonts.dmSerifDisplay(
                                fontSize: 32,
                                color: const Color(0xFF283593),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppLanguageService.translate("pick_lang_desc"),
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 32),
                            GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 1.4,
                              children: [
                                _buildLangCard("EN", "English", "English", selectedLang == "en", "en"),
                                _buildLangCard("BM", "Bahasa Melayu", "Bahasa Malaysia", selectedLang == "ms", "ms"),
                                _buildLangCard("ZH", "中文", "Chinese", selectedLang == "zh", "zh"),
                                _buildLangCard("TA", "தமிழ்", "Tamil", selectedLang == "ta", "ta"),
                              ],
                            ),
                            const SizedBox(height: 32),
                            Text(
                              "${AppLanguageService.translate("showing_in")}${_getLanguageLabel(selectedLang).toUpperCase()}",
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[400],
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 16),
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
                                  Text(
                                    translatedText,
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      color: Colors.black87,
                                      height: 1.6,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  const Divider(),
                                  const SizedBox(height: 16),
                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 12,
                                    runSpacing: 8,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.play_circle_filled, color: Colors.grey, size: 24),
                                          const SizedBox(width: 8),
                                          Text(
                                            AppLanguageService.translate("listen_aloud"),
                                            style: GoogleFonts.inter(
                                              color: Colors.grey[600],
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE8EAF6),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.language, color: Color(0xFF3F51B5), size: 14),
                                            const SizedBox(width: 4),
                                            Text(
                                              AppLanguageService.translate("auto_translated"),
                                              style: GoogleFonts.inter(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: const Color(0xFF3F51B5),
                                              ),
                                            ),
                                          ],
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
                          onPressed: () {
                            AppLanguageService.registerDynamicTranslations(solveResponse.analysisTranslations);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UnderstandGivenScreen(
                                  solveResponse: solveResponse,
                                  langCode: selectedLang,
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
                                AppLanguageService.translate("got_it_breakdown"),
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
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showServerSettingsDialog(BuildContext context) {
    final controller = TextEditingController(text: ApiService.baseUrl);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: const Color(0xFFFAF7EE),
          title: Row(
            children: [
              const Icon(Icons.dns, color: Color(0xFF3F51B5)),
              const SizedBox(width: 12),
              Text(
                "Server Connection",
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 20, color: const Color(0xFF283593)),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Enter your computer's local IP address and port (e.g. 192.168.1.50:5000) so your phone can connect to the server.",
                style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700], height: 1.4),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  labelText: "Backend Server URL",
                  hintText: "192.168.x.x:5000",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  prefixIcon: const Icon(Icons.link, color: Color(0xFF3F51B5)),
                ),
                style: GoogleFonts.inter(fontSize: 14),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: GoogleFonts.inter(color: Colors.grey[600], fontWeight: FontWeight.w600)),
            ),
            ElevatedButton(
              onPressed: () {
                ApiService.setBaseUrl(controller.text.trim());
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "Server updated to: ${ApiService.baseUrl}",
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                    ),
                    backgroundColor: const Color(0xFF2E7D32),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3F51B5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              child: Text("Save", style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  String _getLanguageLabel(String langCode) {
    switch (langCode.toLowerCase()) {
      case 'ms':
        return 'Bahasa Melayu';
      case 'zh':
        return '中文';
      case 'ta':
        return 'தமிழ்';
      case 'en':
      default:
        return 'English';
    }
  }

  Widget _buildLangCard(String code, String name, String sub, bool isSelected, String langCode) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedLang = langCode;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8EAF6) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF3F51B5) : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  code,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? const Color(0xFF3F51B5) : Colors.black87,
                  ),
                ),
                Text(
                  sub,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey[400],
                  ),
                ),
              ],
            ),
            if (isSelected)
              const Positioned(
                top: 0,
                right: 0,
                child: Icon(Icons.check_circle, color: Color(0xFF3F51B5), size: 20),
              ),
          ],
        ),
      ),
    );
  }
}
