import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_screen.dart';

class CoverPage extends StatelessWidget {
  const CoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7EE),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
            ),
            child: Stack(
              children: [
                // Content
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32.0,
                    vertical: 20.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 10),
                      // Version Chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8EAF6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'v 1.2 · Year 3–6',
                          style: GoogleFonts.inter(
                            color: const Color(0xFF5C6BC0),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Title
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Logic',
                              style: GoogleFonts.dmSerifDisplay(
                                color: Colors.black,
                                fontSize: 64,
                                height: 0.9,
                              ),
                            ),
                            TextSpan(
                              text: 'Lens',
                              style: GoogleFonts.dmSerifDisplay(
                                color: const Color(0xFF3F51B5),
                                fontSize: 64,
                                height: 0.9,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Description
                      RichText(
                        text: TextSpan(
                          style: GoogleFonts.inter(
                            color: Colors.grey[700],
                            fontSize: 16,
                            height: 1.5,
                          ),
                          children: [
                            const TextSpan(
                              text:
                                  'LogicLens is all about visualise the problem, understand the logic and solve maths with confidence. A math companion for primary-school students that ',
                            ),
                            TextSpan(
                              text:
                                  'reads word problems, translates them, and teaches the solving method physically',
                              style: TextStyle(
                                color: Colors.grey[900],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const TextSpan(
                              text:
                                  ' — by dragging numbers and operators into a bar-model canvas.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                      // Feature List
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFeaturePill('OCR question scan'),
                          const SizedBox(height: 8),
                          _buildFeaturePill('BM · 中文 · தமிழ் · EN'),
                          const SizedBox(height: 8),
                          _buildFeaturePill('Given / Missing / Find'),
                          const SizedBox(height: 8),
                          _buildFeaturePill('Drag-drop BODMAS solve'),
                        ],
                      ),
                      const SizedBox(height: 100), // Space for mascot
                    ],
                  ),
                ),
                // Navigation Arrow
                Positioned(
                  left: 32,
                  bottom: 40,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomeScreen(),
                        ),
                      );
                    },
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_forward,
                        color: Color(0xFF3F51B5),
                        size: 32,
                      ),
                    ),
                  ),
                ),
                // Mascot
                Positioned(
                  right: 20,
                  bottom: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF8A65),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Tutor mascot',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Image.asset(
                        'assets/bee_mascot.png',
                        width: 150,
                        height: 150,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturePill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check, size: 18, color: Color(0xFF4CAF50)),
          const SizedBox(width: 8),
          Text(
            text,
            style: GoogleFonts.inter(
              color: Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
