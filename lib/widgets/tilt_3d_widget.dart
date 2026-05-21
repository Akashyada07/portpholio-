import 'package:flutter/material.dart';

class Tilt3DWidget extends StatefulWidget {
  final Widget child;
  const Tilt3DWidget({super.key, required this.child});

  @override
  State<Tilt3DWidget> createState() => _Tilt3DWidgetState();
}

class _Tilt3DWidgetState extends State<Tilt3DWidget> {
  double x = 0.0;
  double y = 0.0;
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() {
        isHovered = false;
        x = 0.0;
        y = 0.0;
      }),
      onHover: (details) {
        final size = context.size;
        if (size == null) return;

        final dx = details.localPosition.dx;
        final dy = details.localPosition.dy;

        setState(() {
          y = -((dx - size.width / 2) / size.width) * 0.4;
          x = ((dy - size.height / 2) / size.height) * 0.4;
        });
      },
      child: AnimatedContainer(
        duration: isHovered ? const Duration(milliseconds: 100) : const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        transformAlignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(isHovered ? x : 0.0)
          ..rotateY(isHovered ? y : 0.0)
          ..scale(isHovered ? 1.03 : 1.0),
        child: RepaintBoundary(child: widget.child),
      ),
    );
  }
}
