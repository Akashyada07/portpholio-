import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/portfolio_config.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

  Future<void> _launchUrl(String urlStr) async {
    final url = Uri.parse(urlStr);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 600;
    
    final cardBgColor = isDark ? Colors.white.withOpacity(0.02) : Colors.white.withOpacity(0.85);
    final borderColor = isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.05);
    final textColor = isDark ? Colors.white70 : Colors.black87.withOpacity(0.7);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        children: [
          if (isMobile) ...[
            _buildSocials(context),
            const SizedBox(height: 20),
            _buildCopyright(textColor),
            const SizedBox(height: 12),
            _buildMadeWith(textColor),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCopyright(textColor),
                _buildSocials(context),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
            const SizedBox(height: 12),
            _buildMadeWith(textColor),
          ]
        ],
      ),
    );
  }

  Widget _buildCopyright(Color textColor) {
    return Text(
      "© ${DateTime.now().year} ${PortfolioConfig.name}. All rights reserved.",
      style: TextStyle(
        fontSize: 14,
        color: textColor,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildMadeWith(Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Made with ",
          style: TextStyle(fontSize: 14, color: textColor, fontWeight: FontWeight.w500),
        ),
        const Icon(Icons.favorite, color: Colors.redAccent, size: 16),
        Text(
          " using ",
          style: TextStyle(fontSize: 14, color: textColor, fontWeight: FontWeight.w500),
        ),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Colors.purpleAccent, Colors.orangeAccent],
          ).createShader(bounds),
          child: const Text(
            "Flutter",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSocials(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSocialIcon(context, Icons.code_rounded, PortfolioConfig.githubUrl, "GitHub"),
        const SizedBox(width: 12),
        _buildSocialIcon(context, Icons.link_rounded, PortfolioConfig.linkedinUrl, "LinkedIn"),
        const SizedBox(width: 12),
        _buildSocialIcon(context, Icons.mail_outline_rounded, "mailto:${PortfolioConfig.email}", "Email"),
      ],
    );
  }

  Widget _buildSocialIcon(BuildContext context, IconData icon, String url, String tooltip) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconBgColor = isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03);
    final iconBorderColor = isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.08);
    final iconColor = isDark ? Colors.purpleAccent : Colors.purple;

    return Tooltip(
      message: tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => _launchUrl(url),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
              border: Border.all(color: iconBorderColor, width: 1),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
        ),
      ),
    );
  }
}
