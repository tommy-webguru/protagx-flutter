import 'package:flutter/material.dart';

class MonthSelector extends StatefulWidget {
  final DateTime initialDate;
  final void Function(DateTime newDate) onUpdate;

  const MonthSelector({
    super.key,
    required this.initialDate,
    required this.onUpdate,
  });

  @override
  State<MonthSelector> createState() => _MonthSelectorState();
}

class _MonthSelectorState extends State<MonthSelector> {
  final List<String> months = ['Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember'];
  late DateTime _currentDate;

  @override
  void initState() {
    super.initState();
    _currentDate = DateTime(widget.initialDate.year, widget.initialDate.month);
  }

  void _changeMonth(int delta) {
    setState(() {
      _currentDate = DateTime(_currentDate.year, _currentDate.month + delta);
    });
    widget.onUpdate(_currentDate);
  }

  Widget _buildCircleButton(IconData icon, VoidCallback onPressed) {
    return SizedBox(
      width: 32,
      height: 32,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
          side: const BorderSide(color: Color(0xFF666666), width: 2),
        ),
        onPressed: onPressed,
        child: Icon(icon, size: 24, color: Colors.black),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final monthName = months[_currentDate.month - 1]; //DateFormat.MMMM().format(_currentDate); // "May"
    final year = _currentDate.year; // 2025

    return Padding(padding: EdgeInsets.only(top: 20.0),
      child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildCircleButton(Icons.arrow_left, () => _changeMonth(-1)),
        const SizedBox(width: 12),
        Expanded(
          child: Center(
            child: Text(
              "$monthName $year",
              style: TextStyle(
                color: Color(0xFF666666),
                fontSize: 27,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        _buildCircleButton(Icons.arrow_right, () => _changeMonth(1)),
      ],
      ),
    );
  }
}