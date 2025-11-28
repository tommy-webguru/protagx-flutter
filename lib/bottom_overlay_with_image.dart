import 'dart:math';

import 'package:flutter/material.dart';

class BottomOverlayWithImage extends StatelessWidget {
  final VoidCallback? onImageTap;

  const BottomOverlayWithImage({super.key, this.onImageTap});

  @override
  Widget build(BuildContext context) {
    const double containerHeight = 30;
    const double imageHeight = 150;
    var totalHeight = max(containerHeight, imageHeight);

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: SizedBox(
        height: totalHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Main overlay container
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: containerHeight,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 128),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
              ),
            ),

            // Fully clickable image
            Positioned(
              bottom: -10,
              left: -10,
              child: MouseRegion(
                cursor: SystemMouseCursors.click, // 👈 sets hand cursor
                child: GestureDetector(
                onTap: () {
                  onImageTap!();
                },
                child: SizedBox(
                  width: imageHeight,
                  height: imageHeight,
                  child: Image.asset(
                    'assets/images/giraffe.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}