import 'package:flutter/material.dart';

class MarketCheckboxWidget extends StatelessWidget {
  final bool isChecked;
  final Function(bool) onChanged;

  const MarketCheckboxWidget({super.key, required this.isChecked, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Checkbox(
                value: isChecked ,
                onChanged: (value) {
                  onChanged(value ?? false);
                },
                checkColor: Colors.black,
                activeColor: Colors.white,
                shape: CircleBorder(),
              ),
              SizedBox(width: 10.0),
              Expanded(child: Text(
                "Für Märkte muß hier eine Marktart* ausgewählt werden.",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              ),
              ),
            ]),
        SizedBox(height: 10.0,),
      ],
    );
  }
}
