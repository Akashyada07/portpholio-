import 'package:flutter/material.dart';
import '../widgets/section_title.dart';
import '../widgets/scroll_reveal.dart';
import '../widgets/tilt_3d_widget.dart';

class EducationSection extends StatelessWidget {
  const EducationSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ScrollReveal(
      delay: const Duration(milliseconds: 300),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(title: "Education & Certifications"),
          const SizedBox(height: 40),
          _buildTimelineItem(
            context,
            degree: "Bachelor of Technology (B.Tech)",
            field: "Computer Science & Engineering (CSE)",
            institution: "Technocrats Institute of Technology (TIT), Bhopal",
            date: "2021 - 2025",
            description: "Completed core studies in Software Engineering, Mobile Application Architecture, Data Structures, and Database Management Systems with a focus on cross-platform development.",
            isFirst: true,
          ),
          _buildTimelineItem(
            context,
            degree: "Flutter Development Certification",
            field: "State Management & Advanced Widgets",
            institution: "Online Certification / Training",
            date: "2025",
            description: "Certified expertise in building production-ready apps using clean architecture, Bloc/Cubit state models, external REST integrations, and localized database management.",
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    BuildContext context, {
    required String degree,
    required String field,
    required String institution,
    required String date,
    required String description,
    bool isFirst = false,
    bool isLast = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBgColor = isDark ? Colors.white.withOpacity(0.03) : Colors.white.withOpacity(0.85);
    final borderColor = isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05);
    final shadowColor = isDark ? Colors.black.withOpacity(0.2) : Colors.purple.withOpacity(0.03);
    final textColor = isDark ? Colors.white : Colors.black87;
    final subColor = isDark ? Colors.purpleAccent : Colors.purple;
    final descColor = isDark ? Colors.white70 : Colors.black87;
    final dotBorderColor = isDark ? const Color(0xFF0F172A) : Colors.white;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 50,
            child: Column(
              children: [
                Container(
                  width: 3,
                  height: 30,
                  color: isFirst ? Colors.transparent : Colors.purple,
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.orangeAccent,
                    shape: BoxShape.circle,
                    border: Border.all(color: dotBorderColor, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orangeAccent.withOpacity(0.6),
                        blurRadius: 12,
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 3,
                    decoration: BoxDecoration(
                      gradient: isLast
                          ? null
                          : const LinearGradient(
                              colors: [Colors.purple, Colors.indigo],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                      color: isLast ? Colors.transparent : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 40.0),
              child: Tilt3DWidget(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: cardBgColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: borderColor, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: shadowColor,
                        blurRadius: 15,
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        degree,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            "$field | $institution",
                            style: TextStyle(
                              fontSize: 16,
                              color: subColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              date,
                              style: TextStyle(
                                fontSize: 14,
                                color: textColor.withOpacity(0.8),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 16,
                          color: descColor,
                          height: 1.6,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
