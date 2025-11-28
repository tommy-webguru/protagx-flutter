import 'package:flutter/material.dart';

enum CalendarFilterSelection {
  all,
  moFr,
  saSo,
  forenoon,
  afternoon,
}

class CalendarFilter extends StatefulWidget {
  final bool isMobile;
  final List<CalendarFilterSelection> selection;
  final void Function(List<CalendarFilterSelection>) onSelectionChanged;

  const CalendarFilter({
    super.key,
    required this.selection,
    required this.onSelectionChanged, required this.isMobile,
  });

  @override
  State<CalendarFilter> createState() => CalendarFilterState();
}

class CalendarFilterState extends State<CalendarFilter> {
  late List<CalendarFilterSelection> _activeSelections;

  static const List<CalendarFilterSelection> _otherButtons = [
    CalendarFilterSelection.moFr,
    CalendarFilterSelection.saSo,
    CalendarFilterSelection.forenoon,
    CalendarFilterSelection.afternoon,
  ];

  @override
  void initState() {
    super.initState();
    _activeSelections = List.from(widget.selection.isEmpty ? [CalendarFilterSelection.all] : widget.selection);
  }

  void _onPressed(CalendarFilterSelection selection) {
    setState(() {
      if (selection == CalendarFilterSelection.all) {
        _activeSelections = _otherButtons.toList();
      } else {
        _activeSelections.remove(CalendarFilterSelection.all);

        // Toggle selection
        if (_activeSelections.contains(selection)) {
          _activeSelections.remove(selection);
        } else {
          _activeSelections.add(selection);
        }

        // If all 4 are activated → automatically switch to “All”
        if (_otherButtons.every((s) => _activeSelections.contains(s))) {
          _activeSelections = [CalendarFilterSelection.all];
        }

        // If nothing is active → back to “All”
        if (_activeSelections.isEmpty) {
          _activeSelections = [CalendarFilterSelection.all];
        }
      }
    });

    widget.onSelectionChanged(_activeSelections);
  }

  bool _isActive(CalendarFilterSelection selection) => _activeSelections.contains(selection);

  ButtonStyle _buttonStyle(bool isActive) {
      final buttonStyle = ElevatedButton.styleFrom(
        backgroundColor: Color(0xFFEFEFEF),
        foregroundColor: Color(0xFF666666),
        side: const BorderSide(color: Color(0xFF666666), width: 1.0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: EdgeInsets.symmetric(horizontal: 20.0),
        minimumSize: Size(120, 32),
        alignment: Alignment.center, // Ensure text is centered
      );

      final buttonStyleSelected = ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF191919),
        side: const BorderSide(color: Color(0xFF13245B), width: 3.0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: EdgeInsets.symmetric(horizontal: 20.0),
        minimumSize: Size(120, 32),
        alignment: Alignment.center, // Ensure text is centered
      );

      return isActive ? buttonStyleSelected : buttonStyle;
  }

  String _label(CalendarFilterSelection selection) {
    switch (selection) {
      case CalendarFilterSelection.all:
        return "Alle";
      case CalendarFilterSelection.moFr:
        return "Mo–Fr";
      case CalendarFilterSelection.saSo:
        return "Sa–So";
      case CalendarFilterSelection.forenoon:
        return "Vormittag";
      case CalendarFilterSelection.afternoon:
        return "Nachmittag";
    }
  }

  @override
  Widget build(BuildContext context) {
    final buttons = CalendarFilterSelection.values.map((selection) {
      final isActive = _isActive(selection);
      return Flexible(
          fit: FlexFit.tight,
          child:
          Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0),
      child: SizedBox(
      height: 32.0,
      child: ElevatedButton(
          style: _buttonStyle(isActive),
          onPressed: () => _onPressed(selection),
           child: Text(_label(selection),
             overflow: TextOverflow.ellipsis,
             maxLines: 1,
             softWrap: false,
               style: TextStyle(
               color: isActive ? Color(0xFF13245B) : Color(0xFF666666),
                fontSize: 16,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w700,
               ),
           ),
        ),
        ),
          )
      );
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child:
          // First Row: Buttons
          widget.isMobile
              ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: buttons,
          )
              : Center(child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10.0,
            children: buttons,
          ),
          ),

    );
  }

  void onPressed(int selection) {
    setState(() {
      // _selection = selection;
    });
  }
}