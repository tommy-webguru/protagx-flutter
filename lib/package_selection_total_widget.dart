import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PackageSelectionTotalWidget extends StatelessWidget {
  final double total;

  const PackageSelectionTotalWidget({super.key, required this.total});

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
              child: Text(
                textAlign: TextAlign.left,
                'Paketpreis',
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
    );
  }
}