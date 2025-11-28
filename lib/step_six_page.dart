import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'page_provider.dart';

class StepSixPage extends StatelessWidget {
  final bool isMobile;
  const StepSixPage({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    var paddingHorizontal = isMobile ? 20.0 : 60.0;

    return isMobile ?
    Container(
      color: Colors.white,
      padding: EdgeInsets.only(top: 40.0, left: paddingHorizontal, right: paddingHorizontal),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Buchung angefragt',
            style: TextStyle(
              color: Color(0xFF13245B),
              fontSize: 24,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 20.0),
          Text(
            'Vielen Dank für Deine Buchung! Sobald wir Deine Buchung bearbeitet und '
                'bestätigt haben, erhältst du eine Benachrichtigung von uns. Dieser Prozess '
                'dauert in der Regel etwa zwei Wochen. Es besteht jedoch kein '
                'Rechtsanspruch. Bei weiteren Fragen stehen wir Dir gerne über unseren '
                'Support-Service zur Verfügung.',
            style: TextStyle(
              color: Color(0xFF13245B),
              fontSize: 18,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w400,
            ),
          ),

          Center(child:
          Padding(
            padding: const EdgeInsets.all(10.0),
            child:
            SizedBox(
              height: 300,
              child: Image.asset("assets/images/clown.jpg"),
            ),),),
          Center(child:
          ElevatedButton(
              style: ElevatedButton.styleFrom(
                  fixedSize: Size.fromHeight(50.0),
                  foregroundColor: Colors.black,
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                      side: BorderSide(color: Colors.black)
                  )
              ),
              onPressed: () {
                context.read<PageProvider>().setPage("StatusPage");
              },
              child: Text(
                  "Buchungsübersicht".toUpperCase(),
                  style: TextStyle(
                    color: Color(0xFF13245B),
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  )
              )
          ),
          ),
          SizedBox(height: 40.0),
        ],),)
    :
    Container(
      color: Colors.white,
      padding: EdgeInsets.only(top: 40.0, left: paddingHorizontal, right: paddingHorizontal),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Buchung angefragt',
            style: TextStyle(
              color: Color(0xFF13245B),
              fontSize: 24,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 20.0),
          Text(
            'Vielen Dank für Deine Buchung! Sobald wir Deine Buchung bearbeitet und '
                'bestätigt haben, erhältst du eine Benachrichtigung von uns. Dieser Prozess '
                'dauert in der Regel etwa zwei Wochen. Es besteht jedoch kein '
                'Rechtsanspruch. Bei weiteren Fragen stehen wir Dir gerne über unseren '
                'Support-Service zur Verfügung.',
            style: TextStyle(
              color: Color(0xFF13245B),
              fontSize: 18,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w400,
            ),
          ),

          Center(child:
          Padding(
            padding: const EdgeInsets.all(20.0),
            child:
            SizedBox(
              height: 400,
              child: Image.asset("assets/images/clown.jpg"),
            ),),),
          Center(child:
          ElevatedButton(
              style: ElevatedButton.styleFrom(
                  fixedSize: Size.fromHeight(50.0),
                  foregroundColor: Colors.black,
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                      side: BorderSide(color: Colors.black)
                  )
              ),
              onPressed: () {
                context.read<PageProvider>().setPage("StatusPage");
              },
              child: Text(
                  "Buchungsübersicht".toUpperCase(),
                  style: TextStyle(
                    color: Color(0xFF13245B),
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  )
              )
          ),
          ),
          SizedBox(height: 40.0),
        ],),);
  }
}
