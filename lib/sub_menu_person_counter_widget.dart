import 'package:flutter/material.dart';
import 'sub_menu_person_counter_row.dart';

class SubMenuPersonCounterWidget extends StatelessWidget {
  final bool isMobile;

  const SubMenuPersonCounterWidget({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SubMenuPersonCounterRow(isMobile: isMobile),
      ],
    );
  }
}
