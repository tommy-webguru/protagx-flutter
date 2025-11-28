import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BookingTableTotalWidget extends StatelessWidget {
  final double total;
  final bool nonprofit;
  final String titleOrgFormType;

  const BookingTableTotalWidget({super.key, required this.nonprofit, required this.titleOrgFormType, required this.total});

  @override
  Widget build(BuildContext context) {
    final euroFormatter = NumberFormat.simpleCurrency(
      name: 'EUR', // Currency symbol (optional)
      locale: 'de_DE', // German locale
    );
    final tax = total * 0.19;

    return Padding(
      padding: const EdgeInsets.only(left: 10.0, right: 10.0),
      child: Column(
        children: [
        Row(
            children: [
              Expanded(
                child: Text(
                  textAlign: TextAlign.left,
                  'Gesamtpreis${nonprofit ? ' für $titleOrgFormType' : ""} inkl. 19% MwSt.',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  textAlign: TextAlign.right,
                  euroFormatter.format(total),
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ]
        ),
          Row(
              children: [
                Expanded(
                  child: Text(
                    textAlign: TextAlign.left,
                    'MwSt. 19%',
                    overflow: TextOverflow.ellipsis,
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
                    euroFormatter.format(tax),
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
      ],)
    );
  }
}