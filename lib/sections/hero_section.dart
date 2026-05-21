import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/tilt_3d_widget.dart';
import '../widgets/scroll_reveal.dart';
import '../config/portfolio_config.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ScrollReveal(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 40,
            runSpacing: 60,
            children: [
              SizedBox(
                width: isDesktop ? 500 : double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _AvailableBadge(),
                    const SizedBox(height: 24),
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: isDark
                            ? [Colors.purpleAccent, Colors.indigoAccent, Colors.orangeAccent]
                            : [Colors.purple.shade700, Colors.indigo.shade700, Colors.orange.shade800],
                      ).createShader(bounds),
                      child: const Text(
                        PortfolioConfig.name,
                        style: TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Icon(Icons.code_rounded, color: isDark ? Colors.purpleAccent : Colors.purple, size: 32),
                        const SizedBox(width: 12),
                        Text(
                          PortfolioConfig.role,
                          style: TextStyle(
                            fontSize: 28, 
                            fontWeight: FontWeight.w600, 
                            color: Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black87
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        ElevatedButton(
                          onPressed: () async {
                            final Uri url = Uri.base.resolve(PortfolioConfig.resumeUrl);
                            try {
                              await launchUrl(url);
                            } catch (e) {
                              debugPrint('Could not launch resume URL: $e');
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E293B),
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 10,
                            shadowColor: Colors.black26,
                          ),
                          child: const Text("Download Resume", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Colors.purpleAccent, Colors.orangeAccent]),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.all(2),
                          child: TextButton(
                            onPressed: () async {
                              final Uri url = Uri.parse('mailto:${PortfolioConfig.email}');
                              if (await canLaunchUrl(url)) {
                                  await launchUrl(url);
                              }
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF0F172A) : Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: Text(
                              "Let's Talk", 
                              style: TextStyle(
                                color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87, 
                                fontSize: 16, 
                                fontWeight: FontWeight.bold
                              )
                            ),
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: isDesktop ? null : double.infinity,
                child: const Center(child: FloatingAvatar()),
              ),
            ],
          ),
          const SizedBox(height: 80),
          const _QuickStatsPanel(),
        ],
      ),
    );
  }
}

class _AvailableBadge extends StatelessWidget {
  const _AvailableBadge();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.04) : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(color: isDark ? Colors.black.withOpacity(0.1) : Colors.purple.withOpacity(0.02), blurRadius: 10),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PulsingDot(),
          const SizedBox(width: 12),
          Text(
            "Available for Work", 
            style: TextStyle(
              fontWeight: FontWeight.bold, 
              color: isDark ? Colors.white : Colors.black87
            )
          ),
        ],
      ),
    );
  }
}

class PulsingDot extends StatefulWidget {
  const PulsingDot({super.key});
  @override
  State<PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<PulsingDot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat(reverse: true);
  }
  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dotColor = isDark ? Colors.greenAccent.shade700 : Colors.green.shade700;
    final shadowColor = isDark ? Colors.greenAccent.shade400 : Colors.green.shade400;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final double pulse = Curves.easeInOutSine.transform(_ctrl.value);
        return Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dotColor,
            boxShadow: [
              BoxShadow(
                color: shadowColor.withOpacity(pulse * 0.8),
                spreadRadius: pulse * 6,
                blurRadius: 14,
              )
            ],
          ),
        );
      },
    );
  }
}

class FloatingAvatar extends StatefulWidget {
  const FloatingAvatar({super.key});
  @override
  State<FloatingAvatar> createState() => _FloatingAvatarState();
}

class _FloatingAvatarState extends State<FloatingAvatar> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final offsetValue = Curves.easeInOutSine.transform(_controller.value);
        return Transform.translate(
          offset: Offset(0, -15 + (offsetValue * 30)),
          child: Tilt3DWidget(
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [Colors.purpleAccent, Colors.orangeAccent], begin: Alignment.topLeft, end: Alignment.bottomRight),
                boxShadow: [
                  BoxShadow(color: Colors.purpleAccent.withOpacity(0.4), blurRadius: 40, spreadRadius: 10, offset: const Offset(0, 10)),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: ClipOval(
                    child: Image.network(
                      'https://avatars.githubusercontent.com/u/142100392?v=4',
                      fit: BoxFit.cover,
                      width: 300,
                      height: 300,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuickStatsPanel extends StatelessWidget {
  const _QuickStatsPanel();

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;
    
    final stats = [
      {
        'title': 'Internship',
        'value': '6+ Months',
        'sub': 'Flutter Developer',
        'color': Colors.purpleAccent,
      },
      {
        'title': 'B.Tech CSE',
        'value': 'Fresher',
        'sub': 'Bhopal, M.P.',
        'color': Colors.indigoAccent,
      },
      {
        'title': 'Core Focus',
        'value': 'Mobile & Web',
        'sub': 'Android / iOS / Web',
        'color': Colors.orangeAccent,
      },
      {
        'title': 'Tech Stack',
        'value': 'Flutter/Dart',
        'sub': 'Bloc, Firebase, Rest APIs',
        'color': Colors.greenAccent,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 2 : 4,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: isMobile ? 1.3 : 1.4,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final st = stats[index];
        return _buildStatCard(
          context,
          title: st['title'] as String,
          value: st['value'] as String,
          sub: st['sub'] as String,
          color: st['color'] as Color,
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required String sub,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBgColor = isDark ? Colors.white.withOpacity(0.03) : Colors.white.withOpacity(0.85);
    final borderColor = isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05);
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white60 : Colors.black87.withOpacity(0.7);

    // Map neon colors to deep high-contrast tones in Light Mode
    Color displayColor = color;
    if (!isDark) {
      if (color == Colors.purpleAccent) {
        displayColor = Colors.purple.shade700;
      } else if (color == Colors.indigoAccent) {
        displayColor = Colors.indigo.shade700;
      } else if (color == Colors.orangeAccent) {
        displayColor = Colors.orange.shade800;
      } else if (color == Colors.greenAccent) {
        displayColor = Colors.green.shade800;
      }
    }

    return Tilt3DWidget(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black.withOpacity(0.1) : Colors.purple.withOpacity(0.02),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: displayColor,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                sub,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: subTextColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
