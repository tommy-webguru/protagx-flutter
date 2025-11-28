import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sprintf/sprintf.dart';

class EventSummaryWidget extends StatelessWidget {
  final String title;
  final String description;
  final DateTimeRange range;
  final double assembly;
  final double dismantling;

  const EventSummaryWidget({super.key, required this.range, required this.description, required this.title, required this.assembly, required this.dismantling});

  @override
  Widget build(BuildContext context) {
    DateFormat formatter = DateFormat('dd.MM.yyyy HH:mm');
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: ShapeDecoration(
        color: Color(0xFFF2F2F2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.isEmpty ? "Veranstaltung" : title,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w400,
            ),
          ),
          Text(
            description.replaceAll('\n', ''),
            overflow: TextOverflow.ellipsis,
            maxLines: 3,
            softWrap: false,
            style: TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(height: 10.0,),
          Text(
            DateFormat('dd.MM.yyyy').format(range.start),
            style: TextStyle(
              color: Colors.black,
              fontSize: 22,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w700,
              height: 0,
            ),
          ),
          SizedBox(height: 20.0,),
          Row(
            spacing: 10.0,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child:Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Start',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: ' ',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontFamily: 'Berlin Type',
                        ),
                      ),
                      TextSpan(
                        text: sprintf("%s Uhr", [formatter.format(range.start)]),
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontFamily: 'Berlin Type',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Ende',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: ' ',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                        fontFamily: 'Berlin Type',
                      ),
                    ),
                    TextSpan(
                      text: sprintf("%s Uhr", [formatter.format(range.end)]),
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Berlin Type',
                      ),
                    ),
                  ],
                ),
              ),
              ),
            ],
          ),

          SizedBox(height: 20.0,),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: SizedBox(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Hinweis: ',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontFamily: 'Berlin Type',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: getText(assembly, dismantling),
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontFamily: 'Berlin Type',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String getText(double assembly, double dismantling) {
    String text = '';

    if(assembly == 1) {
      text += 'Die Aufbauzeit beträgt $assembly Stunde. ';
    } else if(assembly > 1) {
      text += 'Die Aufbauzeit beträgt $assembly Stunden. ';
    }

    if (dismantling == 1) {
      text += 'Die Abbauzeit beträgt $dismantling Stunde. ';
    } else if (dismantling > 1) {
      text += 'Die Abbauzeit beträgt $dismantling Stunden. ';
    }

    if (assembly > 0 || dismantling > 0) {
      text += 'Dies ist bei der Veranstaltungsplanung zu berücksichtigen.';
    }

    return text;
  }
}