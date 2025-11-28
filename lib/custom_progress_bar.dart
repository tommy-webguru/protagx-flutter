import 'package:flutter/material.dart';

class CustomProgressBar extends StatelessWidget {
  final String text;
  final int value; // from 0 to 650

  const CustomProgressBar({
    super.key,
    required this.text,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = (value.clamp(0, 650)) / 650;

    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: Color(0xFFEFEFEF),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Stack(
        children: [
          // Background progress
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress,
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFFB5D4B7), // hellgrün
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          // Centered text
          Center(
            child: Text(
              text,
              style: TextStyle(
                color: Color(0xFF357A5D),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}