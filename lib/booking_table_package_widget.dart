import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sprintf/sprintf.dart';

import 'package.dart';

class BookingTablePackageWidget extends StatelessWidget {
  final Package package;
  final double price;

  const BookingTablePackageWidget({
    super.key,
    required this.package,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    final euroFormatter = NumberFormat.simpleCurrency(
      name: 'EUR', // Currency symbol (optional)
      locale: 'de_DE', // German locale
    );
    return (package != Package.none)
        ? Padding(
            padding: const EdgeInsets.only(left: 10.0, right: 10.0),
            child: Row(
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.w400,
                          ),
                          text: sprintf("1 x %s", [getPackageLabel(package)]),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    textAlign: TextAlign.right,
                    euroFormatter.format(price),
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          )
        : SizedBox.shrink();
  }

  // @override
  // Widget build(BuildContext context) {
  //   final euroFormatter = NumberFormat.simpleCurrency(
  //     name: 'EUR', // Currency symbol (optional)
  //     locale: 'de_DE', // German locale
  //   );
  //   return (package != Package.none) ?
  //   RichText(
  //     text: TextSpan(
  //       children: [
  //         TextSpan(
  //           text: "**",
  //           style: TextStyle(color: Colors.black, fontFeatures: [FontFeature.superscripts()],
  //             fontSize: 16,
  //             fontFamily: 'Berlin Type',
  //             fontWeight: FontWeight.w400,),
  //         ),
  //         TextSpan(
  //           style: TextStyle(
  //             color: Colors.black,
  //             fontSize: 16,
  //             fontFamily: 'Berlin Type',
  //             fontWeight: FontWeight.w400,),
  //           text: sprintf(") aus %s im Gesamtwert von ${euroFormatter.format(price)}", [getPackageLabel(package)]),
  //         ),
  //       ],
  //     ),
  //   )
  //       : SizedBox.shrink();
  // }

  String getPackageLabel(Package package) {
    switch (package) {
      case Package.S:
        return "Paket 1";
      case Package.M:
        return "Paket 2";
      case Package.L:
        return "Paket 3";
      default:
        break;
    }

    return "Paket X";
  }
}
