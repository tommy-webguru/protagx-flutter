import 'package:flutter/material.dart';

class BookingTableOptionalWidget extends StatelessWidget {
  final int counter;

  const BookingTableOptionalWidget({super.key, required this.counter});

  @override
  Widget build(BuildContext context) {
    return (counter > 0) ? Column(children: [
      Text(
        'Weitere Auswahl',
        style: TextStyle(
          color: Colors.black,
          fontSize: 18,
          fontFamily: 'Berlin Type',
          fontWeight: FontWeight.w700,
        ),
      ),
      SizedBox(height: 10.0),
    ],)
        : SizedBox.shrink();
  }
}