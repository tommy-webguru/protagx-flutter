import 'package:flutter/material.dart';

class NonProfitCheckboxWidget extends StatelessWidget {
  final bool nonprofit;
  final Function(bool) onChanged;

  const NonProfitCheckboxWidget({super.key, required this.nonprofit, required this.onChanged});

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
                value: nonprofit,
                onChanged: (value) {
                  onChanged(value ?? false);
                },
                checkColor: Colors.black,
                activeColor: Colors.white,
                shape: CircleBorder(),
              ),
              SizedBox(width: 10.0),
              Expanded(child: Text(
                "Ich buche für eine gemeinnützige Organisation/ Institution.",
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
