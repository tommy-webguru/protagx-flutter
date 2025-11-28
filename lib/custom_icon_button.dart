import 'package:flutter/material.dart';

class CustomIconButton extends StatelessWidget {
  final bool isActive;
  final String assetPath;
  final Function() onPressed;

  const CustomIconButton({
    super.key,
    required this.assetPath,
    required this.onPressed, required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Material(
        color: isActive ? Colors.white : Color(0xFFEFEFEF),
        shape: const CircleBorder(),
        elevation: 0,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          splashColor: Colors.grey.withValues(alpha: 0.3),
          hoverColor: Colors.grey.withValues(alpha: 0.15),
          child: Container(
            width: 48,
            height: 48,
            decoration: _boxDecoration(isActive),
            padding: const EdgeInsets.all(4),
            child: Image.asset(
              assetPath,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }

  Decoration _boxDecoration(bool isActive) {
    return isActive ?
    BoxDecoration(
      border: Border.all(color: const Color(0xFF13245B), width: 3),
      shape: BoxShape.circle,
    ) :
    BoxDecoration(
      border: Border.all(color: const Color(0xFF666666), width: 3),
      shape: BoxShape.circle,
    );
  }
}