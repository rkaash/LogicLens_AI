import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'question_input_screen.dart';
import 'services/app_language_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLanguageService.currentLanguage,
      builder: (context, langCode, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFFAF7EE),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  _buildHeader(context),
                  const SizedBox(height: 24),
                  _buildMissionCard(context),
                  const SizedBox(height: 24),
                  _buildSectionHeader(
                    AppLanguageService.translate("example_questions"),
                    AppLanguageService.translate("new_tag_count"),
                  ),
                  const SizedBox(height: 16),
                  _buildTaskCard(
                    title: AppLanguageService.translate("pins_sample_title"),
                    subtitle: AppLanguageService.translate("pins_sample_sub"),
                    tags: [
                      _buildTag("Heuristics", const Color(0xFFE8EAF6), const Color(0xFF3F51B5)),
                      _buildTag("NEW", const Color(0xFFFFEBEE), const Color(0xFFC62828)),
                    ],
                    showArrow: true,
                  ),
                  const SizedBox(height: 12),
                  _buildTaskCard(
                    title: AppLanguageService.translate("pencil_boxes_title"),
                    subtitle: AppLanguageService.translate("pencil_boxes_sub"),
                    tags: [
                      _buildTag("Mixed Ops", const Color(0xFFFFF3E0), const Color(0xFFE65100)),
                      _buildTag("NEW", const Color(0xFFFFEBEE), const Color(0xFFC62828)),
                    ],
                    showArrow: true,
                  ),
                  const SizedBox(height: 12),
                  _buildTaskCard(
                    title: AppLanguageService.translate("spending_rm50_title"),
                    subtitle: AppLanguageService.translate("spending_rm50_sub"),
                    tags: [
                      _buildTag("Money", const Color(0xFFE0F2F1), const Color(0xFF00695C)),
                    ],
                    showCheck: true,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _getGreetingKey() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'good_morning';
    if (hour < 17) return 'good_afternoon';
    return 'good_evening';
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE8EAF6), width: 2),
            image: const DecorationImage(
              image: AssetImage('assets/bee_mascot.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            AppLanguageService.translate(_getGreetingKey()),
            style: GoogleFonts.inter(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        // Child-friendly dynamic language dropdown menu in place of the 7-day streak
        PopupMenuButton<String>(
          initialValue: AppLanguageService.currentLanguage.value,
          onSelected: (String langCode) {
            AppLanguageService.setLanguage(langCode);
          },
          itemBuilder: (BuildContext context) => [
            const PopupMenuItem<String>(
              value: 'en',
              child: Row(
                children: [
                  Text("🇬🇧 "),
                  SizedBox(width: 8),
                  Text("English"),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'ms',
              child: Row(
                children: [
                  Text("🇲🇾 "),
                  SizedBox(width: 8),
                  Text("Melayu"),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'zh',
              child: Row(
                children: [
                  Text("🇨🇳 "),
                  SizedBox(width: 8),
                  Text("中文"),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'ta',
              child: Row(
                children: [
                  Text("🇮🇳 "),
                  SizedBox(width: 8),
                  Text("தமிழ்"),
                ],
              ),
            ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFFB74D).withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.language, color: Color(0xFFE65100), size: 16),
                const SizedBox(width: 6),
                Text(
                  AppLanguageService.currentLanguage.value == 'en'
                      ? 'EN'
                      : AppLanguageService.currentLanguage.value == 'ms'
                          ? 'BM'
                          : AppLanguageService.currentLanguage.value == 'zh'
                              ? '中文'
                              : 'தமிழ்',
                  style: GoogleFonts.inter(
                    color: const Color(0xFFE65100),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_drop_down, color: Color(0xFFE65100), size: 16),
              ],
            ),
          ),
        ),

      ],
    );
  }


  Widget _buildMissionCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF283593),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          // Mascot Peeking
          Positioned(
            right: 10,
            top: 10,
            child: Image.asset(
              'assets/bee_mascot_peeking.png',
              width: 80,
              height: 80,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLanguageService.translate("todays_mission"),
                  style: GoogleFonts.inter(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLanguageService.translate("solve_3_problems"),
                  style: GoogleFonts.dmSerifDisplay(
                    color: Colors.white,
                    fontSize: 28,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 20),
                // Progress Bar
                Stack(
                  children: [
                    Container(
                      height: 8,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Container(
                      height: 8,
                      width: (MediaQuery.of(context).size.width - 88) / 3,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB74D),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLanguageService.translate("done_1_3"),
                      style: GoogleFonts.inter(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      AppLanguageService.translate("pts_to_go"),
                      style: GoogleFonts.inter(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const QuestionInputScreen()),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    height: 54,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4511E),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            AppLanguageService.translate("add_question"),
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String trailing) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          trailing,
          style: GoogleFonts.inter(
            color: Colors.grey[500],
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildTaskCard({
    required String title,
    required String subtitle,
    required List<Widget> tags,
    bool showArrow = false,
    bool showCheck = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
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
              color: const Color(0xFFFAF7EE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text("?=", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: tags),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: GoogleFonts.inter(
                    color: Colors.black,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (showArrow)
            Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[300]),
          if (showCheck)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Color(0xFFE0F2F1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, size: 14, color: Color(0xFF00695C)),
            ),
        ],
      ),
    );
  }

  Widget _buildTag(String text, Color bgColor, Color textColor) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
