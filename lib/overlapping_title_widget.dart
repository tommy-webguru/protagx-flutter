import 'package:flutter/material.dart';

import 'overlay_screen.dart';
import 'scroll_container.dart';

class OverlappingTitleWidget extends StatefulWidget {
  final bool isPushedDown;
  final OverlayScreen overlayScreen;
  final bool isMobile;
  final String title;
  final VoidCallback onClose;
  final Widget child;
  final bool centerOnBuild;
  final bool extendedHeight;

  const OverlappingTitleWidget({
    super.key,
    required this.title,
    required this.onClose,
    required this.child,
    this.centerOnBuild = false,
    this.extendedHeight = false,
    required this.isMobile,
    required this.overlayScreen,
    required this.isPushedDown,
  });

  @override
  State<OverlappingTitleWidget> createState() => _OverlappingTitleWidgetState();
}

class _OverlappingTitleWidgetState extends State<OverlappingTitleWidget> {
  Offset position = const Offset(100, 80);
  double containerHeight = 600.0;
  double containerMargin = 10;
  double _bottomSpacer = 0.0;
  double _heightAdjustment = 0.0;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    containerHeight = widget.isMobile ? 500.0 : 600.0;
    _heightAdjustment = widget.isMobile ? 70 : 20.0;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (widget.centerOnBuild) {
      final screenSize = MediaQuery.of(context).size;
      final containerWidth = screenSize.width < 600
          ? screenSize.width - (2 * containerMargin)
          : screenSize.width.clamp(600.0, 1000.0);

      // Determine height correctly
      double headerHeight = widget.isMobile ? 10.0 :  120.0;
      double footerHeight = widget.isMobile ? 140.0 :  80.0;
      final calculatedHeight = widget.extendedHeight
          ? screenSize.height - headerHeight - footerHeight
          : widget.isMobile ? 500.0 : 600.0;

      final centerX = (screenSize.width - containerWidth) / 2;
      final centerY = (screenSize.height - calculatedHeight) / 2;

      position = Offset(centerX, centerY - _heightAdjustment);

      if (widget.isPushedDown && widget.overlayScreen == OverlayScreen.booking) {
        position = Offset(centerX, (screenSize.height / 3) - _heightAdjustment);
      }

      WidgetsBinding.instance.addPostFrameCallback((_) => _updateBottomSpacer(context));
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();

    super.dispose();
  }

  void _updateBottomSpacer(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final overflow = calculateOverflow(position.dy, containerHeight, screenHeight);
    final adjustment = 140.0;

    setState(() {
      _bottomSpacer = overflow + (overflow > 0 ? adjustment : 0);
    });
  }

  double calculateOverflow(double top, double widgetHeight, double screenHeight) {
    final bottom = top + widgetHeight;
    final overflow = bottom - screenHeight;
    return overflow > 0 ? overflow : 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final containerWidth = screenSize.width < 600
        ? screenSize.width - (2 * containerMargin)
        : screenSize.width.clamp(600.0, 1000.0);

    // Determine dynamic height if extendedHeight is true
    double headerHeight = widget.isMobile ? 10.0 :  120.0;
    double footerHeight = widget.isMobile ? 140.0 :  80.0;
    final dynamicHeight = screenSize.height - headerHeight - footerHeight;

    containerHeight = widget.extendedHeight ? dynamicHeight : widget.isMobile ? 500.0 : 600.0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: position.dx,
          top: position.dy,
          child: GestureDetector(
            behavior: HitTestBehavior.deferToChild,
            onPanUpdate: (details) {
              setState(() {
                position += details.delta;
              });
              _updateBottomSpacer(context);
            },
            child: MouseRegion(
              cursor: SystemMouseCursors.move,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Container + Button combined in larger transparent hit-test box
                  SizedBox(
                    width: containerWidth,
                    height: containerHeight + 24, // Add height to cover button above
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Actual UI container
                        Positioned(
                          top: 24,
                          child: Container(
                            width: containerWidth,
                            height: containerHeight,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Color(0xFF666666)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12), // 💡 match parent's radius

                                child: ScrollContainer(bottomSpacer: _bottomSpacer, child: widget.child),
                            ),
                          ),


                        ),

                        // Title button fully within hit test region
                        Positioned(
                          top: 0,
                          left: containerWidth / (widget.isMobile ? 8 : 4),
                          right: containerWidth / (widget.isMobile ? 8 : 4),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: containerWidth / 2,
                              maxHeight: 48,
                            ),
                            child: ElevatedButton(
                              onPressed: widget.onClose,
                              style: ElevatedButton.styleFrom(
                                minimumSize: Size(containerWidth / 2, 48),
                                backgroundColor: Color(0xFF324fa3),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                widget.title,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontFamily: 'Berlin Type',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}