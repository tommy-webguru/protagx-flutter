import 'package:flutter/material.dart';


class ParticipantsAndSizeSelector extends StatefulWidget {
  final bool isMobile;

  const ParticipantsAndSizeSelector({
    super.key,
    required this.participants,
    required this.buttonPerson,
    required this.onChanged,
    required this.isMobile,
  });

  final int participants;
  final Map<String, int> buttonPerson; // e.g. {'10-20': 20, '21-50': 50}
  final Function(int) onChanged;

  @override
  State<ParticipantsAndSizeSelector> createState() => ParticipantsAndSizeSelectorState();
}

class ParticipantsAndSizeSelectorState extends State<ParticipantsAndSizeSelector> {
  late int _participants;

  @override
  void initState() {
    super.initState();
    _participants = widget.participants;
  }

  void _selectRange(int value) {
    setState(() {
      _participants = value;
    });
    widget.onChanged(_participants);
  }

  ButtonStyle _style(bool active) {
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFFFFFFF),
      foregroundColor: Color(0xFF666666),
      side: const BorderSide(color: Color(0xFF666666), width: 1.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      fixedSize: Size.fromHeight(32.0),
      minimumSize: Size(30, 32),
      alignment: Alignment.center, // Ensure text is centered
    );

    final buttonStyleSelected = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFB5D4B7),
      foregroundColor: Color(0xFFB5D4B7),
      side: const BorderSide(color: Color(0xFF357A5D), width: 1.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      fixedSize: Size.fromHeight(32.0),
      minimumSize: Size(60, 32),
      alignment: Alignment.center, // Ensure text is centered
    );

    return active ? buttonStyleSelected : buttonStyle;
  }

  @override
  Widget build(BuildContext context) {
    return
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10.0,
        children: widget.buttonPerson.entries.map((entry) {
          final isActive = _participants == entry.value;
          return Expanded(child: ElevatedButton(
              style: _style(isActive),
              onPressed: () => _selectRange(entry.value),
              child: Text(entry.key,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  color: isActive ? Color(0xFF0E4C38) : Color(0xFF333333),
                  fontSize: 20,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              ),
          )
          );
        }).toList(),
    );
  }
}