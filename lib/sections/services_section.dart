import 'dart:ui';
import 'package:flutter/material.dart';
import '../widgets/section_title.dart';
import '../widgets/scroll_reveal.dart';
import '../widgets/tilt_3d_widget.dart';

class ServicesSection extends StatelessWidget {
  const ServicesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    final services = [
      {
        'title': 'Mobile Development',
        'desc': 'Creating premium, fluid cross-platform applications in Flutter & Dart for iOS and Android with customized native channel plugins.',
        'icon': Icons.phone_android_rounded,
        'glowColor': Colors.purpleAccent,
      },
      {
        'title': 'API & Backend Integration',
        'desc': 'Integrating high-speed RESTful JSON APIs, database systems, structured serialization architectures, and reactive Cubit/Bloc states.',
        'icon': Icons.api_rounded,
        'glowColor': Colors.indigoAccent,
      },
      {
        'title': 'UI/UX Translation',
        'desc': 'Converting custom layouts, high-fidelity mockups, and interactive designs from Figma into pixel-perfect, smooth-scrolling code structures.',
        'icon': Icons.brush_rounded,
        'glowColor': Colors.orangeAccent,
      },
      {
        'title': 'Cloud Infrastructure',
        'desc': 'Structuring secure document stores on Cloud Firestore, setting up OAuth logins, hosting files, and deploying Firebase cloud features.',
        'icon': Icons.cloud_done_rounded,
        'glowColor': Colors.cyanAccent,
      },
    ];

    return ScrollReveal(
      delay: const Duration(milliseconds: 200),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(title: "Services Offered"),
          const SizedBox(height: 40),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isMobile ? 1 : 2,
              mainAxisSpacing: 24,
              crossAxisSpacing: 24,
              childAspectRatio: isMobile ? 1.4 : 1.6,
            ),
            itemCount: services.length,
            itemBuilder: (context, index) {
              final s = services[index];
              return _buildServiceCard(
                context,
                title: s['title'] as String,
                desc: s['desc'] as String,
                icon: s['icon'] as IconData,
                glowColor: s['glowColor'] as Color,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(
    BuildContext context, {
    required String title,
    required String desc,
    required IconData icon,
    required Color glowColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBgColor = isDark ? Colors.white.withOpacity(0.03) : Colors.white.withOpacity(0.85);
    final borderColor = isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05);
    final textColor = isDark ? Colors.white : Colors.black87;
    final descColor = isDark ? Colors.white70 : Colors.black87.withOpacity(0.7);

    // Map neon colors to deep high-contrast tones in Light Mode
    Color displayGlowColor = glowColor;
    if (!isDark) {
      if (glowColor == Colors.purpleAccent) {
        displayGlowColor = Colors.purple.shade700;
      } else if (glowColor == Colors.indigoAccent) {
        displayGlowColor = Colors.indigo.shade700;
      } else if (glowColor == Colors.orangeAccent) {
        displayGlowColor = Colors.orange.shade800;
      } else if (glowColor == Colors.cyanAccent) {
        displayGlowColor = Colors.teal.shade700;
      }
    }

    final shadowColor = isDark ? displayGlowColor.withOpacity(0.04) : Colors.purple.withOpacity(0.02);

    return Tilt3DWidget(
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 16,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: displayGlowColor.withOpacity(0.12),
                shape: BoxShape.circle,
                border: Border.all(color: displayGlowColor.withOpacity(0.3), width: 1.5),
              ),
              child: Icon(icon, color: displayGlowColor, size: 28),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                desc,
                style: TextStyle(
                  fontSize: 14,
                  color: descColor,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
