import 'package:flutter/material.dart';
import '../widgets/section_title.dart';
import '../widgets/scroll_reveal.dart';
import '../widgets/tilt_3d_widget.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ScrollReveal(
      delay: const Duration(milliseconds: 300),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(title: "Experience"),
          const SizedBox(height: 40),
          _buildTimelineItem(
            context,
            role: "Flutter Developer Intern",
            company: "Teknowxa",
            date: "Aug 2025 - Jan 2026",
            description: "Developed and maintained highly responsive mobile applications using Flutter. Implemented complex state management with Bloc and integrated Firebase and REST APIs for backend communication.",
            isFirst: true,
          ),
          _buildTimelineItem(
            context,
            role: "Flutter Developer",
            company: "Freelance",
            date: "Dec 2025 - Present",
            description: "Designed and developed customized solutions for clients, optimizing app performance and ensuring code scalability. Implemented pixel-perfect UIs based on Figma designs.",
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(BuildContext context, {required String role, required String company, required String date, required String description, bool isFirst = false, bool isLast = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBgColor = isDark ? Colors.white.withOpacity(0.03) : Colors.white.withOpacity(0.85);
    final borderColor = isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05);
    final shadowColor = isDark ? Colors.black.withOpacity(0.2) : Colors.purple.withOpacity(0.03);
    final roleTextColor = isDark ? Colors.white : Colors.black87;
    final descriptionTextColor = isDark ? Colors.white70 : Colors.black87;
    final companyTextColor = isDark ? Colors.purpleAccent : Colors.purple;
    final dateBgColor = isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05);
    final dateTextColor = isDark ? Colors.white70 : Colors.black87;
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
                    color: Colors.orange,
                    shape: BoxShape.circle,
                    border: Border.all(color: dotBorderColor, width: 4),
                    boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.6), blurRadius: 12)],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 3,
                    decoration: BoxDecoration(
                      gradient: isLast ? null : const LinearGradient(colors: [Colors.purple, Colors.indigo], begin: Alignment.topCenter, end: Alignment.bottomCenter),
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
                    boxShadow: [BoxShadow(color: shadowColor, blurRadius: 15)],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(role, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: roleTextColor)),
                      const SizedBox(height: 6),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(company, style: TextStyle(fontSize: 18, color: companyTextColor, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: dateBgColor,
                              borderRadius: BorderRadius.circular(12)
                            ),
                            child: Text(date, style: TextStyle(fontSize: 14, color: dateTextColor, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(description, style: TextStyle(fontSize: 16, color: descriptionTextColor, height: 1.6, fontWeight: FontWeight.w500)),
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
