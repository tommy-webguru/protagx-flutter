import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CheckboxWithLabelAndPriceWidget extends StatefulWidget {
  final int id;
  final String label;
  final double price;
  final int counter;
  final Function(int, int) onChanged;

  const CheckboxWithLabelAndPriceWidget({super.key, required this.id, required this.label, required this.price, required this.counter, required this.onChanged});

  @override
  State<CheckboxWithLabelAndPriceWidget> createState() => CheckboxWithLabelAndPriceWidgetState();
}

class CheckboxWithLabelAndPriceWidgetState extends State<CheckboxWithLabelAndPriceWidget> {
  bool isChecked = false;
  int counter = 0;

  @override
  void initState() {
    super.initState();

    isChecked = widget.counter > 0;
    counter = widget.counter;
  }

  @override
  Widget build(BuildContext context) {
    final euroFormatter = NumberFormat.simpleCurrency(
      name: 'EUR', // Currency symbol (optional)
      locale: 'de_DE', // German locale
    );
    return Padding(
      padding: const EdgeInsets.only(left: 10.0, right: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex:4,
            child: Row(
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
                        counter = isChecked ? 1 : 0;
                        widget.onChanged(widget.id, counter);
                      });
                    },
                  ),
                  SizedBox(width: 10.0),
                  Text(
                    widget.label,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ]),),
          Expanded(
            flex:1,
            child: SizedBox(width:10.0),),

          Expanded(
            child: SizedBox(width:10.0),),
          Expanded(
            child: SizedBox(width:10.0),),
          Expanded(
            child: Text(
              textAlign: TextAlign.right,
              euroFormatter.format(widget.price),
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          Expanded(
            child: Text(
              textAlign: TextAlign.right,
              euroFormatter.format(widget.price * counter),
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w700,
                height: 0,
              ),
            ),
          ),

        ],
      ),
    );
  }

}