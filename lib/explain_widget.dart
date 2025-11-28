import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ExplainWidget extends StatelessWidget {
  final String title;
  final String content;
  final String src;
  final bool isMobile;

  const ExplainWidget({super.key, required this.title, required this.content,  required this.src, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The image takes up 50–60% of the available space
            Expanded(child: Image.asset(
                src,
                fit: BoxFit.scaleDown, // better for aspect ratio
              ),),
            Visibility(visible: !isMobile, child: SizedBox(height: 10.0)),
            Text(
              title,
              textAlign: TextAlign.center,
              softWrap: true,
              style: const TextStyle(
                color: Color(0xFF13245B),
                fontSize: 20,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(child: Text(
              content,
              textAlign: TextAlign.center,
              softWrap: true,
              style: const TextStyle(
                color: Color(0xFF13245B),
                fontSize: 16,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w400,
              ),
            ),)
          ],
        );
      },
    );
  }
}
