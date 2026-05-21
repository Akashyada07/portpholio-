import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../widgets/section_title.dart';
import '../widgets/scroll_reveal.dart';
import '../widgets/tilt_3d_widget.dart';
import '../widgets/github_project_dialog.dart';
import '../config/portfolio_config.dart';

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  late Future<List<dynamic>> _reposFuture;
  String _selectedLanguage = 'All';

  @override
  void initState() {
    super.initState();
    _reposFuture = fetchRepos();
  }

  Future<List<dynamic>> fetchRepos() async {
    final response = await http.get(Uri.parse('https://api.github.com/users/${PortfolioConfig.githubUsername}/repos?sort=updated&per_page=100'));
    if (response.statusCode == 200) {
      final List<dynamic> allRepos = json.decode(response.body);
      // Filter out forks so only original projects are shown
      return allRepos.where((repo) => repo['fork'] == false).toList();
    } else {
      throw Exception('Failed to load repositories');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ScrollReveal(
      delay: const Duration(milliseconds: 400),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(title: "Featured Projects"),
          const SizedBox(height: 24),
          FutureBuilder<List<dynamic>>(
            future: _reposFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: CircularProgressIndicator(color: Colors.purple),
                  ),
                );
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text("Error loading projects: ${snapshot.error}", style: const TextStyle(color: Colors.redAccent)),
                );
              }
              
              final repos = snapshot.data ?? [];
              
              if (repos.isEmpty) {
                return Center(
                  child: Text("No projects found.", style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, fontSize: 18)),
                );
              }

              // Extract unique languages dynamically (soft-coded filters)
              final Set<String> languages = {'All'};
              for (var repo in repos) {
                if (repo['language'] != null) {
                  languages.add(repo['language'].toString());
                }
              }
              final languageList = languages.toList();

              // Filter repositories based on selected language
              final filteredRepos = repos.where((repo) {
                if (_selectedLanguage == 'All') return true;
                return repo['language'] == _selectedLanguage;
              }).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Filter Chips row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: languageList.map((lang) {
                        final isSelected = lang == _selectedLanguage;
                        return Padding(
                          padding: const EdgeInsets.only(right: 12.0, bottom: 20.0),
                          child: ChoiceChip(
                            label: Text(lang),
                            selected: isSelected,
                            onSelected: (val) {
                              setState(() {
                                _selectedLanguage = lang;
                              });
                            },
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : (isDark ? Colors.white70 : Colors.black87),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            backgroundColor: isDark ? Colors.white.withOpacity(0.04) : Colors.white,
                            selectedColor: Colors.purple,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: isSelected
                                    ? Colors.transparent
                                    : (isDark ? Colors.white12 : Colors.black12),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (filteredRepos.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          "No projects match the selected technology.",
                          style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 16),
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isMobile ? 1 : 2,
                        mainAxisSpacing: 30,
                        crossAxisSpacing: 30,
                        childAspectRatio: isMobile ? 1.05 : 1.25,
                      ),
                      itemCount: filteredRepos.length,
                      itemBuilder: (context, index) {
                        final repo = filteredRepos[index];
                        final List<String> tags = [];
                        if (repo['language'] != null) {
                          tags.add(repo['language'].toString());
                        }
                        return _buildProjectCard(
                          context,
                          title: repo['name'] ?? 'Unnamed Project',
                          description: (repo['description'] == null || repo['description'].toString().trim().isEmpty)
                              ? 'Explore the source code, live stats, and technical details of this repository on GitHub.'
                              : repo['description'],
                          icon: Icons.terminal_rounded,
                          tags: tags,
                          repoName: repo['full_name'],
                        );
                      },
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProjectCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required List<String> tags,
    required String repoName,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBgColor = isDark ? Colors.white.withOpacity(0.03) : Colors.white.withOpacity(0.85);
    final borderColor = isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05);
    final shadowColor = isDark ? Colors.black.withOpacity(0.2) : Colors.purple.withOpacity(0.03);
    final titleColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final descColor = isDark ? Colors.white70 : Colors.black87.withOpacity(0.7);
    final tagBgColor = isDark ? Colors.purpleAccent.withOpacity(0.08) : Colors.indigo.withOpacity(0.08);
    final tagTextColor = isDark ? Colors.purpleAccent : Colors.indigo[800];
    final tagBorderColor = isDark ? Colors.purpleAccent.withOpacity(0.2) : Colors.indigo.withOpacity(0.15);

    return GestureDetector(
      onTap: () {
        showGitHubProjectDialog(context, repoName);
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Tilt3DWidget(
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: cardBgColor,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: borderColor, width: 2),
              boxShadow: [
                BoxShadow(color: shadowColor, blurRadius: 24, spreadRadius: 4, offset: const Offset(0, 8)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.purple, Colors.indigo],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.purple.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Icon(icon, color: Colors.white, size: 32),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.06) : Colors.white.withOpacity(0.5),
                        shape: BoxShape.circle,
                        border: isDark ? Border.all(color: Colors.white12) : null,
                      ),
                      child: Icon(Icons.arrow_outward_rounded, color: isDark ? Colors.cyanAccent : Colors.indigo.withOpacity(0.7), size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: titleColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Text(
                    description,
                    style: TextStyle(fontSize: 15, color: descColor, height: 1.6, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.fade,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: tags.map((t) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: tagBgColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tagBorderColor),
                    ),
                    child: Text(t, style: TextStyle(color: tagTextColor, fontSize: 13, fontWeight: FontWeight.w700)),
                  )).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
