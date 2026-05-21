import 'package:flutter/material.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title, 
          style: TextStyle(
            fontSize: 36, 
            fontWeight: FontWeight.w900, 
            color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: 100,
          height: 6,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Colors.purple, Colors.orange]),
            borderRadius: BorderRadius.circular(6),
          ),
        )
      ],
    );
  }
}
