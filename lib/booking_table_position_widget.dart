import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sprintf/sprintf.dart';

class BookingTablePositionWidget extends StatelessWidget {
  final int counter;
  final String title;
  final double price;
  final bool assigned;

  const BookingTablePositionWidget({super.key, required this.counter, required this.title, required this.assigned, required this.price});

  @override
  Widget build(BuildContext context) {
    final euroFormatter = NumberFormat.simpleCurrency(
      name: 'EUR', // Currency symbol (optional)
      locale: 'de_DE', // German locale
    );
    return Padding(
      padding: const EdgeInsets.only(left: 10.0, right: 10.0),
      child: Row(
          children: [
            Expanded(
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      style: TextStyle(color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,),
                      text: sprintf("%d x %s", [counter, title]),
                    ),
                    TextSpan(
                      text: sprintf("%s", [assigned ? "**" : ""]),
                      style: TextStyle(color: Colors.black, fontFeatures: [FontFeature.superscripts()],
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Text(
                textAlign: TextAlign.right,
                euroFormatter.format(counter.toDouble() * price),
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ]
      ),
    );
  }
}