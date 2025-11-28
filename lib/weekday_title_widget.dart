import 'package:flutter/material.dart';

class WeekdayTitleWidget extends StatelessWidget {
  final isMobile;
  
  WeekdayTitleWidget({super.key, this.isMobile});

  //final List<String> days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final List<String> days = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double totalWidth = constraints.maxWidth;
        double spacing = 8;
        int dayCountPerRow = 7;
        double daySize =
            (totalWidth - (spacing * (dayCountPerRow - 1))) / dayCountPerRow;

        return Container(
          padding: EdgeInsets.symmetric(vertical: 10.0),
          child: Row(
          children: List.generate(days.length, (index) {
            return Padding(
              padding: EdgeInsets.only(right: index != 6 ? spacing : 0),
              child: Container(
                width: daySize,
                // child: Stack(
                alignment: Alignment.center,
                //   children: [
                    child: Text(
                      isMobile ? days[index].substring(0, 1) : days[index],
                      style: TextStyle(
                        color: Color(0xFF13245b),
                        fontSize: 20,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
              //     ],
              //   ),
              ),
            );
          }),
        ),
        );
      },
    );
  }
}
