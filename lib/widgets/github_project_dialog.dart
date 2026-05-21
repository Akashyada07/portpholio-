import 'dart:convert';
import 'dart:math' show pi, min;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

void showGitHubProjectDialog(BuildContext context, String repoName) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: "Dismiss",
    barrierColor: Colors.black.withOpacity(0.7),
    transitionDuration: const Duration(milliseconds: 600),
    pageBuilder: (context, anim1, anim2) {
      return const SizedBox.shrink(); // Handled by transitionBuilder
    },
    transitionBuilder: (context, anim1, anim2, child) {
      // 3D flip animation
      final curve = CurvedAnimation(parent: anim1, curve: Curves.easeOutBack);
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0015)
          ..rotateY(pi * (1 - curve.value)), // Flip from 180 deg to 0
        child: Opacity(
          opacity: anim1.value.clamp(0.0, 1.0),
          child: _GitHubProjectDialog(repoName: repoName),
        ),
      );
    },
  );
}

class _GitHubProjectDialog extends StatefulWidget {
  final String repoName;
  const _GitHubProjectDialog({required this.repoName});

  @override
  State<_GitHubProjectDialog> createState() => _GitHubProjectDialogState();
}

class _GitHubProjectDialogState extends State<_GitHubProjectDialog> with SingleTickerProviderStateMixin {
  late Future<Map<String, dynamic>> _repoDataFuture;
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _repoDataFuture = fetchRepoData(widget.repoName);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> fetchRepoData(String repo) async {
    final response = await http.get(Uri.parse('https://api.github.com/repos/$repo'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load repo data (Status: ${response.statusCode})');
    }
  }

  @override
  Widget build(BuildContext context) {
    final dialogWidth = min(520.0, MediaQuery.of(context).size.width - 48);

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: AnimatedBuilder(
            animation: _glowController,
            builder: (context, child) {
              return CustomPaint(
                painter: GradientBorderPainter(
                  gradient: const LinearGradient(
                    colors: [Colors.purpleAccent, Colors.indigoAccent, Colors.cyanAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  strokeWidth: 2,
                  radius: 28,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      width: dialogWidth,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A).withOpacity(0.88),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.purpleAccent.withOpacity(0.1 + 0.1 * _glowController.value),
                            blurRadius: 30 + 15 * _glowController.value,
                            spreadRadius: 2 + 2 * _glowController.value,
                          ),
                          BoxShadow(
                            color: Colors.cyanAccent.withOpacity(0.05 + 0.05 * _glowController.value),
                            blurRadius: 20 + 10 * _glowController.value,
                            spreadRadius: 1 + 1 * _glowController.value,
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: child,
                      ),
                    ),
                  ),
                ),
              );
            },
            child: FutureBuilder<Map<String, dynamic>>(
              future: _repoDataFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const _GitHubProjectSkeletonLoader();
                }
                if (snapshot.hasError) {
                  return SizedBox(
                    height: 220,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 48),
                        const SizedBox(height: 16),
                        const Text(
                          "Couldn't fetch details",
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          snapshot.error.toString().split(':').last.trim(),
                          style: const TextStyle(color: Colors.white54, fontSize: 14),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 24),
                        TextButton.icon(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded, size: 18),
                          label: const Text("Close"),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.purpleAccent,
                          ),
                        )
                      ],
                    ),
                  );
                }
                final data = snapshot.data!;
                return _GitHubProjectContentLoaded(data: data);
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _GitHubProjectContentLoaded extends StatefulWidget {
  final Map<String, dynamic> data;
  const _GitHubProjectContentLoaded({required this.data});

  @override
  State<_GitHubProjectContentLoaded> createState() => _GitHubProjectContentLoadedState();
}

class _GitHubProjectContentLoadedState extends State<_GitHubProjectContentLoaded> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;
  late Animation<double> _descFade;
  late Animation<Offset> _descSlide;
  late Animation<double> _statsFade;
  late Animation<double> _statsScale;
  late Animation<double> _langFade;
  late Animation<Offset> _langSlide;
  late Animation<double> _btnFade;
  late Animation<double> _btnScale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _headerFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0.0, -0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOutCubic),
    ));

    _descFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 0.6, curve: Curves.easeOut),
    );
    _descSlide = Tween<Offset>(
      begin: const Offset(-0.05, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 0.6, curve: Curves.easeOutCubic),
    ));

    _statsFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 0.8, curve: Curves.easeOut),
    );
    _statsScale = Tween<double>(begin: 0.85, end: 1.0).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 0.8, curve: Curves.elasticOut),
    ));

    _langFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.6, 0.9, curve: Curves.easeOut),
    );
    _langSlide = Tween<Offset>(
      begin: const Offset(0.0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.6, 0.9, curve: Curves.easeOutCubic),
    ));

    _btnFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.75, 1.0, curve: Curves.easeOut),
    );
    _btnScale = Tween<double>(begin: 0.9, end: 1.0).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.75, 1.0, curve: Curves.easeOutBack),
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatRepoSize(int kb) {
    if (kb < 1024) {
      return "$kb KB";
    } else {
      return "${(kb / 1024).toStringAsFixed(1)} MB";
    }
  }

  String _formatLastUpdated(String rawDate) {
    try {
      final updated = DateTime.parse(rawDate).toLocal();
      final now = DateTime.now();
      final difference = now.difference(updated);

      if (difference.inSeconds < 60) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else if (difference.inDays < 30) {
        final weeks = (difference.inDays / 7).floor();
        return '${weeks}w ago';
      } else if (difference.inDays < 365) {
        final months = (difference.inDays / 30).floor();
        return '${months}mo ago';
      } else {
        final years = (difference.inDays / 365).floor();
        return '${years}y ago';
      }
    } catch (_) {
      return 'Recently';
    }
  }

  Future<void> _launchUrl(String urlStr) async {
    final url = Uri.parse(urlStr);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Widget _buildMetaChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final hasHomepage = data['homepage'] != null && data['homepage'].toString().trim().isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        FadeTransition(
          opacity: _headerFade,
          child: SlideTransition(
            position: _headerSlide,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Colors.purpleAccent, Colors.indigoAccent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purpleAccent.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 1,
                      )
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundImage: NetworkImage(data['owner']['avatar_url']),
                    backgroundColor: Colors.transparent,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['name'],
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data['owner']['login'],
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.purpleAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                _InteractiveCloseButton(
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        // Description
        FadeTransition(
          opacity: _descFade,
          child: SlideTransition(
            position: _descSlide,
            child: Text(
              data['description'] ?? 'No description provided for this repository.',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white70,
                height: 1.6,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Metadata Chips Wrap
        FadeTransition(
          opacity: _descFade,
          child: SlideTransition(
            position: _descSlide,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildMetaChip(Icons.storage_rounded, _formatRepoSize(data['size']), Colors.cyanAccent),
                if (data['license'] != null)
                  _buildMetaChip(Icons.gavel_rounded, data['license']['spdx_id'] ?? 'License', Colors.purpleAccent),
                _buildMetaChip(Icons.bug_report_rounded, "${data['open_issues_count']} issues", Colors.redAccent),
                _buildMetaChip(Icons.history_rounded, "Updated ${_formatLastUpdated(data['updated_at'])}", Colors.orangeAccent),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        
        // Stats Row
        FadeTransition(
          opacity: _statsFade,
          child: ScaleTransition(
            scale: _statsScale,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _InteractiveStatTile(
                    icon: Icons.star_rounded,
                    label: "Stars",
                    value: data['stargazers_count'].toString(),
                    themeColor: Colors.amber,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InteractiveStatTile(
                    icon: Icons.call_split_rounded,
                    label: "Forks",
                    value: data['forks_count'].toString(),
                    themeColor: Colors.blueAccent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InteractiveStatTile(
                    icon: Icons.visibility_rounded,
                    label: "Watchers",
                    value: data['watchers_count'].toString(),
                    themeColor: Colors.greenAccent,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        
        // Language Tag
        if (data['language'] != null)
          FadeTransition(
            opacity: _langFade,
            child: SlideTransition(
              position: _langSlide,
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _getLanguageColor(data['language']),
                      boxShadow: [
                        BoxShadow(
                          color: _getLanguageColor(data['language']).withOpacity(0.5),
                          blurRadius: 6,
                          spreadRadius: 1,
                        )
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "Language: ${data['language']}",
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Repository Topics Wrap
        if (data['topics'] != null && (data['topics'] as List).isNotEmpty) ...[
          const SizedBox(height: 16),
          FadeTransition(
            opacity: _langFade,
            child: SlideTransition(
              position: _langSlide,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: (data['topics'] as List).map<Widget>((topic) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.purpleAccent.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.purpleAccent.withOpacity(0.2), width: 1),
                    ),
                    child: Text(
                      "#$topic",
                      style: const TextStyle(
                        color: Colors.purpleAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],

        const SizedBox(height: 32),
        
        // Action Buttons Row / Column
        FadeTransition(
          opacity: _btnFade,
          child: ScaleTransition(
            scale: _btnScale,
            child: buildActionButtons(context, hasHomepage, data),
          ),
        ),
      ],
    );
  }

  Widget buildActionButtons(BuildContext context, bool hasHomepage, Map<String, dynamic> data) {
    final isWide = MediaQuery.of(context).size.width >= 550;

    final githubButton = _PremiumShimmerButton(
      onPressed: () => _launchUrl(data['html_url']),
      icon: const Icon(Icons.open_in_new_rounded, size: 20),
      label: const Text(
        "View on GitHub",
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );

    if (!hasHomepage) {
      return SizedBox(
        width: double.infinity,
        child: githubButton,
      );
    }

    final demoButton = _PremiumSecondaryButton(
      onPressed: () => _launchUrl(data['homepage']),
      icon: const Icon(Icons.play_arrow_rounded, size: 20),
      label: const Text(
        "Live Demo",
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );

    if (isWide) {
      return Row(
        children: [
          Expanded(child: githubButton),
          const SizedBox(width: 16),
          Expanded(child: demoButton),
        ],
      );
    } else {
      return Column(
        children: [
          SizedBox(width: double.infinity, child: githubButton),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: demoButton),
        ],
      );
    }
  }

  Color _getLanguageColor(String? language) {
    if (language == null) return Colors.white;
    switch (language.toLowerCase()) {
      case 'dart':
        return const Color(0xFF00B4AB);
      case 'flutter':
        return const Color(0xFF02569B);
      case 'javascript':
        return const Color(0xFFF7DF1E);
      case 'typescript':
        return const Color(0xFF3178C6);
      case 'html':
        return const Color(0xFFE34F26);
      case 'css':
        return const Color(0xFF1572B6);
      case 'python':
        return const Color(0xFF3776AB);
      case 'java':
        return const Color(0xFF007396);
      case 'c++':
        return const Color(0xFF00599C);
      default:
        return Colors.purpleAccent;
    }
  }
}

class _InteractiveStatTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color themeColor;

  const _InteractiveStatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.themeColor,
  });

  @override
  State<_InteractiveStatTile> createState() => _InteractiveStatTileState();
}

class _InteractiveStatTileState extends State<_InteractiveStatTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutQuad,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: _isHovered ? Colors.white.withOpacity(0.12) : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered ? widget.themeColor.withOpacity(0.6) : Colors.white.withOpacity(0.08),
            width: 1.5,
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: widget.themeColor.withOpacity(0.25),
                    blurRadius: 16,
                    spreadRadius: 1,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        transform: Matrix4.diagonal3Values(_isHovered ? 1.06 : 1.0, _isHovered ? 1.06 : 1.0, 1.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedRotation(
              turns: _isHovered ? 0.05 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Icon(
                widget.icon,
                color: widget.themeColor,
                size: 26,
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumShimmerButton extends StatefulWidget {
  final VoidCallback onPressed;
  final Widget icon;
  final Widget label;

  const _PremiumShimmerButton({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  @override
  State<_PremiumShimmerButton> createState() => _PremiumShimmerButtonState();
}

class _PremiumShimmerButtonState extends State<_PremiumShimmerButton> with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.diagonal3Values(_isHovered ? 1.03 : 1.0, _isHovered ? 1.03 : 1.0, 1.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9333EA).withOpacity(_isHovered ? 0.6 : 0.3),
              blurRadius: _isHovered ? 24 : 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              SizedBox(
                width: double.infinity,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF9333EA),
                        Color(0xFF4F46E5),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: widget.onPressed,
                    icon: widget.icon,
                    label: widget.label,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 56),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _shimmerController,
                    builder: (context, child) {
                      return FractionalTranslation(
                        translation: Offset(-1.5 + _shimmerController.value * 3.0, 0.0),
                        child: Transform.rotate(
                          angle: 0.4,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.0),
                                  Colors.white.withOpacity(0.35),
                                  Colors.white.withOpacity(0.0),
                                ],
                                stops: const [0.35, 0.5, 0.65],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PremiumSecondaryButton extends StatefulWidget {
  final VoidCallback onPressed;
  final Widget icon;
  final Widget label;

  const _PremiumSecondaryButton({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  @override
  State<_PremiumSecondaryButton> createState() => _PremiumSecondaryButtonState();
}

class _PremiumSecondaryButtonState extends State<_PremiumSecondaryButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.diagonal3Values(_isHovered ? 1.03 : 1.0, _isHovered ? 1.03 : 1.0, 1.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: Colors.cyanAccent.withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: OutlinedButton.icon(
          onPressed: widget.onPressed,
          icon: widget.icon,
          label: widget.label,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.cyanAccent,
            side: BorderSide(
              color: _isHovered ? Colors.cyanAccent : Colors.white24,
              width: 1.5,
            ),
            backgroundColor: _isHovered ? Colors.cyanAccent.withOpacity(0.08) : Colors.white.withOpacity(0.03),
            minimumSize: const Size(double.infinity, 56),
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ),
    );
  }
}

class _InteractiveCloseButton extends StatefulWidget {
  final VoidCallback onPressed;
  const _InteractiveCloseButton({required this.onPressed});

  @override
  State<_InteractiveCloseButton> createState() => _InteractiveCloseButtonState();
}

class _InteractiveCloseButtonState extends State<_InteractiveCloseButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedRotation(
        turns: _isHovered ? 0.25 : 0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        child: Container(
          decoration: BoxDecoration(
            color: _isHovered ? Colors.white.withOpacity(0.1) : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white70),
            onPressed: widget.onPressed,
          ),
        ),
      ),
    );
  }
}

class _ShimmerWidget extends StatefulWidget {
  final double width;
  final double height;
  final ShapeBorder shapeBorder;

  const _ShimmerWidget.rectangular({
    required this.width,
    required this.height,
  }) : shapeBorder = const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8)));

  const _ShimmerWidget.circular({
    required this.width,
    required this.height,
  }) : shapeBorder = const CircleBorder();

  @override
  State<_ShimmerWidget> createState() => _ShimmerWidgetState();
}

class _ShimmerWidgetState extends State<_ShimmerWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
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
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: ShapeDecoration(
            shape: widget.shapeBorder,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [
                Color(0xFF1E293B),
                Color(0xFF334155),
                Color(0xFF1E293B),
              ],
              stops: [
                0.0,
                0.3 + 0.4 * _controller.value,
                1.0,
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GitHubProjectSkeletonLoader extends StatelessWidget {
  const _GitHubProjectSkeletonLoader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _ShimmerWidget.circular(width: 48, height: 48),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    _ShimmerWidget.rectangular(width: 180, height: 20),
                    SizedBox(height: 8),
                    _ShimmerWidget.rectangular(width: 100, height: 14),
                  ],
                ),
              ),
              const _ShimmerWidget.circular(width: 32, height: 32),
            ],
          ),
          const SizedBox(height: 24),
          const _ShimmerWidget.rectangular(width: double.infinity, height: 16),
          const SizedBox(height: 8),
          const _ShimmerWidget.rectangular(width: 250, height: 16),
          const SizedBox(height: 20),
          
          // Metadata tags shimmer
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _ShimmerWidget.rectangular(width: 70, height: 26),
              _ShimmerWidget.rectangular(width: 90, height: 26),
              _ShimmerWidget.rectangular(width: 80, height: 26),
            ],
          ),
          const SizedBox(height: 28),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              Expanded(child: _ShimmerWidget.rectangular(width: 80, height: 80)),
              SizedBox(width: 12),
              Expanded(child: _ShimmerWidget.rectangular(width: 80, height: 80)),
              SizedBox(width: 12),
              Expanded(child: _ShimmerWidget.rectangular(width: 80, height: 80)),
            ],
          ),
          const SizedBox(height: 24),
          
          // Topics tags shimmer
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _ShimmerWidget.rectangular(width: 60, height: 22),
              _ShimmerWidget.rectangular(width: 75, height: 22),
              _ShimmerWidget.rectangular(width: 65, height: 22),
            ],
          ),
          const SizedBox(height: 32),
          
          // Responsive button placeholder
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 450;
              if (isWide) {
                return Row(
                  children: const [
                    Expanded(child: _ShimmerWidget.rectangular(width: 150, height: 56)),
                    SizedBox(width: 16),
                    Expanded(child: _ShimmerWidget.rectangular(width: 150, height: 56)),
                  ],
                );
              } else {
                return Column(
                  children: const [
                    _ShimmerWidget.rectangular(width: double.infinity, height: 56),
                    SizedBox(height: 12),
                    _ShimmerWidget.rectangular(width: double.infinity, height: 56),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class GradientBorderPainter extends CustomPainter {
  final Gradient gradient;
  final double strokeWidth;
  final double radius;

  GradientBorderPainter({
    required this.gradient,
    required this.strokeWidth,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..shader = gradient.createShader(rect);

    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
