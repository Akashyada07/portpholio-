import 'package:flutter/material.dart';
import '../widgets/section_title.dart';
import '../widgets/scroll_reveal.dart';
import '../widgets/tilt_3d_widget.dart';

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final skills = [
      {'name': 'Flutter', 'icon': Icons.flutter_dash},
      {'name': 'Dart', 'icon': Icons.code},
      {'name': 'Firebase', 'icon': Icons.local_fire_department},
      {'name': 'REST API', 'icon': Icons.api},
      {'name': 'Git', 'icon': Icons.merge_type},
      {'name': 'Bloc/Cubit', 'icon': Icons.layers},
      {'name': 'Material Design', 'icon': Icons.color_lens},
    ];

    return ScrollReveal(
      delay: const Duration(milliseconds: 200),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(title: "Technical Skills"),
          const SizedBox(height: 40),
          Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [
              ...skills.map((s) => _buildSkillChip(context, s['name'] as String, s['icon'] as IconData)),
              Tilt3DWidget(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Colors.orange, Colors.amber]),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(color: Colors.orange.withOpacity(0.6), blurRadius: 20, spreadRadius: 4)
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("🐍", style: TextStyle(fontSize: 24)),
                      SizedBox(width: 12),
                      Text("Python (Learning...)", style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1E293B), fontSize: 18)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSkillChip(BuildContext context, String name, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBgColor = isDark ? Colors.white.withOpacity(0.05) : Colors.white.withOpacity(0.85);
    final borderColor = isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05);
    final textColor = isDark ? Colors.white70 : Colors.black87;
    final shadowColor = isDark ? Colors.black.withOpacity(0.1) : Colors.purple.withOpacity(0.02);
    final iconColor = isDark ? Colors.purpleAccent : Colors.purple;

    return Tilt3DWidget(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(color: shadowColor, blurRadius: 12, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 12),
            Text(name, style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 17)),
          ],
        ),
      ),
    );
  }
}
