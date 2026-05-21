import 'dart:math' as math;
import 'package:flutter/material.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  const AnimatedBackground({super.key, required this.child});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 25))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Container(color: Theme.of(context).scaffoldBackgroundColor),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _controller.value * 2 * math.pi;
            final size = MediaQuery.of(context).size;
            final blobOpacity = isDark ? 0.35 : 0.15;
            final iconOpacity = isDark ? 0.05 : 0.02;
            final iconColor = isDark ? Colors.white : Colors.black;
            return Stack(
              children: [
                Positioned(
                  top: size.height * 0.2 + math.sin(t) * 100,
                  left: size.width * 0.1 + math.cos(t) * 100,
                  child: _buildBlob(const Color(0xFF9333EA), 400, blobOpacity), // Purple
                ),
                Positioned(
                  top: size.height * 0.5 + math.cos(t * 0.7) * 120,
                  right: size.width * 0.1 + math.sin(t * 0.7) * 100,
                  child: _buildBlob(const Color(0xFFD946EF), 500, blobOpacity), // Fuchsia
                ),
                Positioned(
                  bottom: size.height * 0.1 + math.sin(t * 1.3) * 90,
                  left: size.width * 0.3 + math.cos(t * 1.3) * 90,
                  child: _buildBlob(const Color(0xFF4F46E5), 550, blobOpacity), // Indigo
                ),
                // Faint Floating Icons
                Positioned(
                  top: size.height * 0.15 + math.cos(t) * 40,
                  right: size.width * 0.2,
                  child: Opacity(opacity: iconOpacity, child: Icon(Icons.code, size: 120, color: iconColor)),
                ),
                Positioned(
                  bottom: size.height * 0.3 + math.sin(t) * 50,
                  left: size.width * 0.1,
                  child: Opacity(opacity: iconOpacity, child: Icon(Icons.terminal, size: 100, color: iconColor)),
                ),
                Positioned(
                  top: size.height * 0.7 + math.cos(t * 1.5) * 60,
                  right: size.width * 0.4,
                  child: Opacity(opacity: iconOpacity, child: Icon(Icons.memory, size: 150, color: iconColor)),
                ),
              ],
            );
          },
        ),
        widget.child,
      ],
    );
  }

  Widget _buildBlob(Color color, double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withOpacity(opacity),
            color.withOpacity(opacity * 0.4),
            color.withOpacity(0.0),
          ],
          stops: const [0.0, 0.6, 1.0],
        ),
      ),
    );
  }
}
