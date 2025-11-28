import 'dart:math';

import 'package:flutter/material.dart';

class HorizontalScrollbarWrapper extends StatefulWidget {
  final List<Widget> children;

  const HorizontalScrollbarWrapper({super.key, required this.children});

  @override
  State<HorizontalScrollbarWrapper> createState() => HorizontalScrollbarWrapperState();
}

class HorizontalScrollbarWrapperState extends State<HorizontalScrollbarWrapper> {
  final _scrollController = ScrollController();
  bool showScrollbar = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        showScrollbar = _scrollController.hasClients &&
            _scrollController.position.maxScrollExtent > 0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final parentWidth = constraints.maxWidth;
        return Scrollbar(
          controller: _scrollController,
          thumbVisibility: true,
          notificationPredicate: (_) => true,
          child:
          SingleChildScrollView(
            controller: _scrollController,
            physics: ClampingScrollPhysics(),
            scrollDirection: Axis.horizontal,
            child: Padding(
                padding: showScrollbar ? EdgeInsets.only(bottom: 32.0) : EdgeInsets.zero,
                child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: max(650, parentWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: widget.children,
                    ),
                  ),
                ]
            )
            ),
          ),
        );
      },
    );
  }
}