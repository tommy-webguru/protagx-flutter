import 'package:flutter/material.dart';

import 'sub_menu_event_row.dart';
import 'event_type.dart';

class SubMenuEventWidget extends StatelessWidget {
  final bool isMobile;
  final EventType eventType;

  const SubMenuEventWidget({super.key, required this.isMobile, required this.eventType});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
        SubMenuEventRow(eventType: eventType, isMobile: isMobile),
      ],);
  }
}