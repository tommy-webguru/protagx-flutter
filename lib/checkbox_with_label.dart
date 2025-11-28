import 'package:flutter/material.dart';

class CheckBoxWithLabel extends StatefulWidget {
  final bool isChecked;
  final String label;
  final Function(bool) onChanged;

  const CheckBoxWithLabel({super.key, required this.label, required this.onChanged, required this.isChecked});

  @override
  State<CheckBoxWithLabel> createState() => CheckBoxWithLabelState();
}

class CheckBoxWithLabelState extends State<CheckBoxWithLabel> {
  bool isChecked = false;
  int counter = 0;

  @override
  void initState() {
    super.initState();

    isChecked = widget.isChecked;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Checkbox(
            fillColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return Color(0xFF324fa3);
              }
              return Colors.white;
            }),
            checkColor: Colors.white,
            value: isChecked,
            onChanged: (value) {
              setState(() {
                isChecked = value ?? false;
                widget.onChanged(isChecked);
              });
            },
          ),
          SizedBox(width: 10.0),
          Expanded(child: Text(
            widget.label,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w400,
            ),
          ),)
        ]);
  }

}