import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'calendar_booking_type.dart';
import 'sub_menu_time_row.dart';
import 'calendar_date.dart';
import 'delayed_checkbox_tile.dart';
import 'draft.dart';
import 'sub_menu_time_title_row.dart';

class SubMenuTimeWidget extends StatelessWidget {
  final Map<DateTime, CalendarBookingType> period;
  final List<CalendarDate> calendarDays;
  final bool isMobile;
  final Function() onDone;

  const SubMenuTimeWidget({super.key, required this.isMobile, required this.calendarDays, required this.onDone, required this.period});

  @override
  Widget build(BuildContext context) {
    return Consumer<Draft>(
        builder: (context, draft, child)
    {
      return LayoutBuilder(
        builder: (context, constraints) {
          return isMobile ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Zu welcher Tageszeit planst Du?', style: TextStyle(
                  color: Color(0xFF191919),
                  fontSize: 16,
                  fontFamily: 'Berlin Type',
                  fontWeight: FontWeight.w700,
                ),),
                SizedBox(height: 20.0,),
                ..._buildButtons(context, draft, isMobile),
                SizedBox(height: 10.0,),
                DelayedCheckboxTile(onClick: (bool checked) {
                  if (checked) {
                    onDone();
                  }
                },)
              ]) : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Zu welcher Tageszeit planst Du?',
                  style: TextStyle(
                    color: Color(0xFF191919),
                    fontSize: 16,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 30.0),
                ..._buildButtons(context, draft, isMobile),
                SizedBox(height: 10.0,),
                DelayedCheckboxTile(onClick: (bool checked) {
                  if (checked) {
                    onDone();
                  }
                },)
              ])
          ;
        },
      );
    });
  }

  // Builds buttons with spacing
  List<Widget> _buildButtons(BuildContext context, Draft draft, bool isMobile) {
    if (calendarDays.isEmpty || calendarDays.length < 3) {
      return [Text("Kein Belegungsplan verfügbar.",
        style: TextStyle(
          color: Color(0xFF191919),
          fontSize: 16,
          fontFamily: 'Berlin Type',
          fontWeight: FontWeight.w700,
        ),)];
    }
    return [
      SubMenuTimeTitleRow(isMobile: isMobile),
      SizedBox(height: 20.0),
        SubMenuTimeRow(calendarDate: calendarDays[0], period: period, isMobile: isMobile, onChange: (dateTime, bookingType ) {
          print("$dateTime, $bookingType");
          draft.retainOnlyDatesInList(calendarDays);
          draft.updateCalendarPeriod(dateTime, bookingType);
        },),
        SizedBox(height: 20.0),
      SubMenuTimeRow(calendarDate: calendarDays[1], period: period, isMobile: isMobile, onChange: (dateTime , bookingType ) {
        print("$dateTime, $bookingType");
        draft.retainOnlyDatesInList(calendarDays);
        draft.updateCalendarPeriod(dateTime, bookingType);
      },),
        SizedBox(height: 20.0),
      SubMenuTimeRow(calendarDate: calendarDays[2], period: period, isMobile: isMobile, onChange: (dateTime , bookingType ) {
        print("$dateTime, $bookingType");
        draft.retainOnlyDatesInList(calendarDays);
        draft.updateCalendarPeriod(dateTime, bookingType);
      },),
      ];
  }
}
