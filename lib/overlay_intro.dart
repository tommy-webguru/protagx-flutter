import 'package:flutter/material.dart';

import 'intro_slider.dart';
import 'overlapping_title_widget.dart';
import 'overlay_screen.dart';

class OverlayIntro extends StatelessWidget {
  final bool isMobile;
  final Function() onDone;
  final Function() onClose;
  final Function() onExit;

  const OverlayIntro({
    super.key,
    required this.isMobile,
    required this.onDone,
    required this.onClose,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints)
    {
      double footerHeight = isMobile ? 95.0 :  145.0;

      return Center(
        child: OverlappingTitleWidget(
          isPushedDown: false,
          overlayScreen: OverlayScreen.help,
          key: const ValueKey('titleWidget'),
          onClose: () {
            onClose();
          },
          isMobile: isMobile,
          title: "So geht's!",
          centerOnBuild: true,
          extendedHeight: true,
          child: SizedBox(height: constraints.maxHeight - footerHeight,
              child: IntroSlider(
                onDone: onDone,
                isMobile: isMobile,
                onExit: () {
            onExit();
          },)),
        ),
      );
    },
  );
  }
}
