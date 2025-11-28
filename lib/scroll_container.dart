import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'external_support_notifier.dart';
import 'scroll_request.dart';

class ScrollContainer extends StatefulWidget {
  final double bottomSpacer;
  final Widget child;

  const ScrollContainer({super.key, required this.child, required this.bottomSpacer});

  @override
  State<ScrollContainer> createState() => _ScrollContainerState();
}

class _ScrollContainerState extends State<ScrollContainer> {
  final GlobalKey _childKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();

  // To avoid multiple scrolling for the same request
  ScrollRequest? _lastProcessedScrollRequest;

  double _bottomSpacer = 0.0;
  double _childHeight = 0;
  final double _maxHeight = 600;

  @override
  void initState() {
    super.initState();

    _bottomSpacer = widget.bottomSpacer;

    WidgetsBinding.instance.addPostFrameCallback((_) => _measureHeight());
  }

  @override
  void didUpdateWidget(covariant ScrollContainer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.bottomSpacer != widget.bottomSpacer) {
      // trigger animation or update
      setState(() {
        _bottomSpacer = widget.bottomSpacer;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) => _measureHeight());
    }
  }

  void _measureHeight() {
    final context = _childKey.currentContext;
    if (context != null) {
      final size = context.size;
      if (size != null) {
        setState(() {
          _childHeight = size.height + _bottomSpacer;
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();

    super.dispose();
  }

  Future<void> _performScrollToWidget(GlobalKey key, ExternalSupportNotifier notifier) async {
    // Short delay to ensure widget layout is complete,
    // especially if the key belongs to a widget that just became visible.
    await Future.delayed(const Duration(milliseconds: 50));

    final context = key.currentContext;
    if (context != null) {
      await Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        alignment: 0.0, // Scroll up
      );
    }
    // Important: Reset the request in the notifier after it has been processed
    // This should only be done once per new request.
    notifier.clearScrollToKeyRequest();
  }

  @override
  Widget build(BuildContext context) {
    final bool needsScroll = _childHeight > _maxHeight;

    return Consumer<ExternalSupportNotifier>(
        builder: (context, notifier, child)
    {
      final currentRequest = notifier.scrollToKeyRequest;

      if (currentRequest != null && currentRequest != _lastProcessedScrollRequest) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _performScrollToWidget(currentRequest.key, notifier);
            _lastProcessedScrollRequest = currentRequest;
          }
        });
      }

      return Container(
        width: double.infinity,
        color: Colors.transparent,
        child: ScrollbarTheme(
          data: ScrollbarThemeData(
            thumbColor: WidgetStateProperty.all(Color(0xFF324fa3)),
            thickness: WidgetStateProperty.all(16.0),
            radius: Radius.circular(0),
          ),
          child: Scrollbar(
            interactive: true,
            scrollbarOrientation: ScrollbarOrientation.right,
            controller: _scrollController,
            thumbVisibility: needsScroll,
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  Offstage(
                    offstage: true,
                    child: MeasureSize(
                      key: _childKey,
                      onChange: (size) {
                        if (size.height != _childHeight) {
                          setState(() => _childHeight = size.height);
                        }
                      },
                      child: _buildContent(),
                    ),
                  ),
                  _buildContent(),
                  SizedBox(height: _bottomSpacer)
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildContent() {
    return widget.child;
  }
}

class MeasureSize extends StatefulWidget {
  final Widget child;
  final void Function(Size size) onChange;

  const MeasureSize({
    required Key key,
    required this.onChange,
    required this.child,
  }) : super(key: key);

  @override
  State<MeasureSize> createState() => _MeasureSizeState();
}

class _MeasureSizeState extends State<MeasureSize> {
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final size = context.size;
      if (size != null) {
        widget.onChange(size);
      }
    });
    return widget.child;
  }
}