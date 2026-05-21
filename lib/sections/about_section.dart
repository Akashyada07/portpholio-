import 'dart:ui';
import 'package:flutter/material.dart';
import '../widgets/section_title.dart';
import '../widgets/scroll_reveal.dart';
import '../widgets/tilt_3d_widget.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBgColor = isDark ? Colors.white.withOpacity(0.03) : Colors.white.withOpacity(0.85);
    final borderColor = isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05);
    final textColor = isDark ? Colors.white70 : Colors.black87;
    final shadowColor = isDark ? Colors.black.withOpacity(0.2) : Colors.purple.withOpacity(0.03);

    return ScrollReveal(
      delay: const Duration(milliseconds: 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(title: "Professional Summary"),
          const SizedBox(height: 40),
          Tilt3DWidget(
            child: Container(
              padding: const EdgeInsets.all(48),
              decoration: BoxDecoration(
                color: cardBgColor,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: borderColor, width: 2),
                boxShadow: [
                  BoxShadow(color: shadowColor, blurRadius: 24, spreadRadius: 2),
                ],
              ),
              child: Text(
                "I am a passionate Flutter Developer with a 6+ months internship at Teknowxa and a recent B.Tech CSE Fresher. I specialize in building highly responsive, beautiful, and performant cross-platform applications. My core expertise includes state management with Bloc/Cubit, REST API integration, and Firebase backend services. I thrive on creating seamless user experiences with a strong focus on clean architecture and modern UI/UX design principles.",
                style: TextStyle(fontSize: 18, height: 1.8, color: textColor, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
