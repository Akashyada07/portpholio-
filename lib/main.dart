import 'dart:ui';
import 'package:flutter/material.dart';
import 'widgets/animated_background.dart';
import 'widgets/nav_bar.dart';
import 'widgets/footer.dart';
import 'sections/hero_section.dart';
import 'sections/about_section.dart';
import 'sections/services_section.dart';
import 'sections/skills_section.dart';
import 'sections/experience_section.dart';
import 'sections/education_section.dart';
import 'sections/projects_section.dart';
import 'sections/contact_section.dart';

void main() {
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatefulWidget {
  const PortfolioApp({super.key});

  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Akash.Dev - Portfolio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.purple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      darkTheme: ThemeData(
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.purple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
      ),
      themeMode: _themeMode,
      home: PortfolioHomePage(onThemeToggle: _toggleTheme),
    );
  }
}

class PortfolioHomePage extends StatefulWidget {
  final VoidCallback onThemeToggle;
  const PortfolioHomePage({super.key, required this.onThemeToggle});

  @override
  State<PortfolioHomePage> createState() => _PortfolioHomePageState();
}

class _PortfolioHomePageState extends State<PortfolioHomePage> {
  final ScrollController _scrollController = ScrollController();
  double _scrollProgress = 0.0;
  bool _showBackToTop = false;

  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _skillsKey = GlobalKey();
  final GlobalKey _projectsKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final showTop = _scrollController.offset > 300;
      if (showTop != _showBackToTop) {
        setState(() {
          _showBackToTop = showTop;
        });
      }

      if (_scrollController.position.maxScrollExtent > 0) {
        setState(() {
          _scrollProgress = _scrollController.offset / _scrollController.position.maxScrollExtent;
          if (_scrollProgress < 0) _scrollProgress = 0;
          if (_scrollProgress > 1) _scrollProgress = 1;
        });
      }
    });
  }

  void _scrollTo(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: AnimatedBackground(
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 120),
                        const HeroSection(),
                        const SizedBox(height: 100),
                        AboutSection(key: _aboutKey),
                        const SizedBox(height: 100),
                        const ServicesSection(),
                        const SizedBox(height: 100),
                        SkillsSection(key: _skillsKey),
                        const SizedBox(height: 100),
                        const ExperienceSection(),
                        const SizedBox(height: 100),
                        const EducationSection(),
                        const SizedBox(height: 100),
                        ProjectsSection(key: _projectsKey),
                        const SizedBox(height: 100),
                        ContactSection(key: _contactKey),
                        const SizedBox(height: 100),
                        const Footer(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Sticky Navbar & Progress
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      height: 4,
                      width: MediaQuery.of(context).size.width * _scrollProgress,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.purple, Colors.orange],
                        ),
                      ),
                    ),
                  ),
                  NavBar(
                    onAbout: () => _scrollTo(_aboutKey),
                    onSkills: () => _scrollTo(_skillsKey),
                    onProjects: () => _scrollTo(_projectsKey),
                    onContact: () => _scrollTo(_contactKey),
                    onThemeToggle: widget.onThemeToggle,
                  ),
                ],
              ),
            ),
            // Back to Top Button
            Positioned(
              bottom: 30,
              right: 30,
              child: IgnorePointer(
                ignoring: !_showBackToTop,
                child: AnimatedOpacity(
                  opacity: _showBackToTop ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: AnimatedScale(
                    scale: _showBackToTop ? 1.0 : 0.8,
                    duration: const Duration(milliseconds: 300),
                    child: ClipOval(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDark
                                ? Colors.white.withOpacity(0.08)
                                : Colors.white.withOpacity(0.7),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withOpacity(0.12)
                                  : Colors.black.withOpacity(0.12),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                _scrollController.animateTo(
                                  0,
                                  duration: const Duration(milliseconds: 800),
                                  curve: Curves.easeInOut,
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Icon(
                                  Icons.keyboard_arrow_up_rounded,
                                  color: isDark ? Colors.white70 : Colors.black87,
                                  size: 28,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
