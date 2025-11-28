import 'package:flutter/material.dart';
import 'dart:async';

class DelayedCheckboxTile extends StatefulWidget {
  final void Function(bool checked) onClick;
  final bool initialValue;

  const DelayedCheckboxTile({
    super.key,
    required this.onClick,
    this.initialValue = false,
  });

  @override
  State<DelayedCheckboxTile> createState() => _DelayedCheckboxTileState();
}

class _DelayedCheckboxTileState extends State<DelayedCheckboxTile> {
  late bool _checked;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _checked = widget.initialValue;
  }

  void _handleTap() {
    setState(() {
      _checked = !_checked;
    });

    // If a timer is already running, cancel
    _delayTimer?.cancel();

    // Delay the callback
    _delayTimer = Timer(const Duration(milliseconds: 500), () {
      widget.onClick(_checked);
    });
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _handleTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            fillColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return Color(0xFF324fa3);
              }
              return Colors.white;
            }),
            checkColor: Colors.white,
            value: _checked,
            onChanged: (_) => _handleTap(),
          ),
          const SizedBox(width: 8),
          const Text("Ich plane eine längere Veranstaltung",
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: Color(0xFF191919),
              fontSize: 16,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w400,
            ),),
        ],
      ),
    );
  }
}