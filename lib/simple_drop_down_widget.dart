import 'package:flutter/material.dart';

class SimpleDropDownWidget extends StatefulWidget {
  final String label;
  final String content;
  final List<String> values;
  final String placeholder;
  final String hint;
  final bool enabled;
  final Function(String) onChanged;

  const SimpleDropDownWidget({
    super.key,
    this.enabled = true,
    required this.label,
    required this.placeholder,
    required this.content,
    required this.onChanged,
    this.hint = '',
    required this.values,
  });

  @override
  State<SimpleDropDownWidget> createState() => SimpleDropDownWidgetState();
}

class SimpleDropDownWidgetState extends State<SimpleDropDownWidget> {
  late String? selectedValue;

  @override
  void initState() {
    super.initState();
    selectedValue = widget.content.isEmpty ? null : widget.content;
  }

  String getDisplayText(String value) {
    if (value == 'none') return 'Bitte auswählen';
    return value.replaceAll('_', ' ');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      alignment: Alignment.topLeft,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            widget.label,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w700,
            ),
          ),
          Container(
            decoration: ShapeDecoration(
              color: widget.enabled ? Colors.white : Colors.grey.shade200,
              shape: RoundedRectangleBorder(
                side: const BorderSide(width: 1, color: Color(0xFF666666)),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: selectedValue == '' ? null : selectedValue,
                hint: Text(widget.placeholder),
                icon: const Icon(Icons.arrow_drop_down),
                style: const TextStyle(
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                  fontSize: 16,
                  color: Colors.black,
                ),
                items: widget.values.map((value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(getDisplayText(value)),
                  );
                }).toList(),
                onChanged: widget.enabled
                    ? (newValue) {
                  setState(() {
                    selectedValue = newValue;
                  });
                  widget.onChanged(newValue!);
                }
                    : null,
              ),
            ),
          ),
          if (widget.hint.isNotEmpty)
            Text(
              widget.hint,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              softWrap: false,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 14,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w400,
              ),
            ),
        ],
      ),
    );
  }
}
