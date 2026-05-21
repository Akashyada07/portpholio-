import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/scroll_reveal.dart';
import '../widgets/tilt_3d_widget.dart';
import '../config/portfolio_config.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBgColor = isDark ? const Color(0xFF1E293B) : const Color(0xFF0F172A);
    final borderColor = isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.12);

    return ScrollReveal(
      delay: const Duration(milliseconds: 500),
      child: Container(
        padding: EdgeInsets.all(isDesktop ? 56 : 32),
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(48),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 40, offset: const Offset(0, 20)),
          ],
        ),
        child: Column(
          children: [
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Colors.purple, Colors.orange],
              ).createShader(bounds),
              child: const Text(
                "Let's Build Something Awesome",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "I'm currently looking for new opportunities. Whether you have a question or just want to say hi, I'll try my best to get back to you!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.white70, height: 1.7, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 48),
            
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 1, child: _buildContactInfo()),
                  const SizedBox(width: 48),
                  const Expanded(flex: 1, child: MessageForm()),
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildContactInfo(),
                  const SizedBox(height: 48),
                  const MessageForm(),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Contact Information", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _buildContactChip(Icons.phone, PortfolioConfig.phone),
            _buildContactChip(Icons.email, PortfolioConfig.email, "mailto:${PortfolioConfig.email}"),
            _buildContactChip(Icons.code, "GitHub", PortfolioConfig.githubUrl),
            _buildContactChip(Icons.link, "LinkedIn", PortfolioConfig.linkedinUrl),
            _buildContactChip(Icons.location_on, PortfolioConfig.location),
          ],
        ),
      ],
    );
  }

  Widget _buildContactChip(IconData icon, String text, [String? url]) {
    return GestureDetector(
      onTap: () async {
        if (url != null) {
          final Uri uri = Uri.parse(url);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri);
          }
        }
      },
      child: MouseRegion(
        cursor: url != null ? SystemMouseCursors.click : MouseCursor.defer,
        child: Tilt3DWidget(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 22),
                const SizedBox(width: 12),
                Text(text, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MessageForm extends StatefulWidget {
  const MessageForm({super.key});

  @override
  State<MessageForm> createState() => _MessageFormState();
}

class _MessageFormState extends State<MessageForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Send me a Message", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            _buildTextField(label: "Your Name", icon: Icons.person, controller: _nameController),
            const SizedBox(height: 20),
            _buildTextField(label: "Your Email", icon: Icons.email, controller: _emailController),
            const SizedBox(height: 20),
            _buildTextField(label: "Message", icon: Icons.message, maxLines: 4, controller: _messageController),
            const SizedBox(height: 32),
            Tilt3DWidget(
              child: ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState?.validate() ?? false) {
                    final subject = Uri.encodeComponent("Portfolio Contact: ${_nameController.text}");
                    final body = Uri.encodeComponent("Name: ${_nameController.text}\nEmail: ${_emailController.text}\n\nMessage:\n${_messageController.text}");
                    final Uri mailUrl = Uri.parse("mailto:${PortfolioConfig.email}?subject=$subject&body=$body");
                    if (await canLaunchUrl(mailUrl)) {
                      await launchUrl(mailUrl);
                    } else {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Could not open email client."),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 10,
                  shadowColor: Colors.purple.withOpacity(0.5),
                ),
                child: const Text("Send Message", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({required String label, required IconData icon, int maxLines = 1, TextEditingController? controller}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      validator: (value) => value == null || value.isEmpty ? 'This field is required' : null,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
        prefixIcon: Padding(
          padding: EdgeInsets.only(bottom: maxLines > 1 ? 70 : 0),
          child: Icon(icon, color: Colors.purple.shade300),
        ),
        filled: true,
        fillColor: Colors.black.withOpacity(0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Colors.purple, width: 2),
        ),
      ),
    );
  }
}
