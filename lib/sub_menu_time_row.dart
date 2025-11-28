import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'calendar_booking_type.dart';
import 'calendar_date.dart';

class SubMenuTimeRow extends StatefulWidget {
  final CalendarDate calendarDate;
  final Map<DateTime, CalendarBookingType> period;
  final bool isMobile;
  final Function(DateTime, CalendarBookingType) onChange;

  const SubMenuTimeRow({
    super.key,
    required this.isMobile,
    required this.calendarDate,
    required this.period,
    required this.onChange,
  });

  @override
  State<SubMenuTimeRow> createState() => SubMenuTimeRowState();
}

class SubMenuTimeRowState extends State<SubMenuTimeRow> {
  List<int> booking = List<int>.empty(growable: true);
  bool isMobile = false;
  CalendarDate calendarDate = CalendarDate(date: DateTime.now());

  @override
  void initState() {
    super.initState();

    calendarDate = widget.calendarDate;
    booking = createOccupancyPlan(widget.period, widget.calendarDate);
    isMobile = widget.isMobile;
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd.MM.yyyy');

    return LayoutBuilder(
      builder: (context, constraints) {
        return isMobile
            ? Column(
          spacing: 10.0,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateFormatter.format(calendarDate.date),
                    style: TextStyle(
                      color: Color(0xFF191919),
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Align(alignment: Alignment.topRight, child: Row(
                    spacing: 10.0,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _customButton(booking, 0, 'Vormittags'),
                      _customButton(booking, 1, 'Nachmittags'),
                      _customButton(booking, 2, 'Ganztägig')
                    ],
                  ),)
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 20.0,
                children: [
                  // Left side with two Text widgets spaced
              Text(
                    dateFormatter.format(calendarDate.date),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      color: Color(0xFF191919),
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Expanded(child: Row(
                    spacing: 10.0,
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _customButton(booking, 0, 'Vormittags'),
                      _customButton(booking, 1, 'Nachmittags'),
                      _customButton(booking, 2, 'Ganztägig')
                    ],
                  ),)
                ],
        );
      },
    );
  }

  ButtonStyle _buttonStyle(List<int> booking, int index) {
    int style = 2;

    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFFFFFFF),
      foregroundColor: Color(0xFF666666),
      side: const BorderSide(color: Color(0xFF666666), width: 1.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 5.0 : 20.0),
      fixedSize: Size.fromHeight(32.0),
      minimumSize: Size(isMobile ? 80 : 120, 32),
      alignment: Alignment.center, // Ensure text is centered
    );

    final buttonStyleSelected = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFB5D4B7),
      foregroundColor: Color(0xFFB5D4B7),
      side: const BorderSide(color: Color(0xFF357A5D), width: 1.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 5.0 : 20.0),
      fixedSize: Size.fromHeight(32.0),
      minimumSize: Size(isMobile ? 80 : 120, 32),
      alignment: Alignment.center, // Ensure text is centered
    );

    final buttonStyleBooked = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFBDCDE7),
      disabledBackgroundColor: Color(0xFFBDCDE7),
      side: const BorderSide(color: Color(0xFF324FA3), width: 1.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 5.0 : 20.0),
      fixedSize: Size.fromHeight(32.0),
      minimumSize: Size(isMobile ? 80 : 120, 32),
      alignment: Alignment.center, // Ensure text is centered
    );

    if (index < booking.length && index >= 0) {
      style = booking[index];
    }

    switch (style) {
      case 0:
        return buttonStyle;
      case 1:
        return buttonStyleSelected;
      default:
        return buttonStyleBooked;
    }
  }

  static Color _textColor(List<int> booking, int index) {
    int style = 2;

    final color = Color(0xFF333333);
    final colorSelected = Color(0xFF0E4C38);
    final colorBooked = Color(0xFF13245B);

    if (index < booking.length && index >= 0) {
      style = booking[index];
    }

    switch (style) {
      case 0:
        return color;
      case 1:
        return colorSelected;
      default:
        return colorBooked;
    }
  }

  bool isDisabled(int index) {
    if (index < booking.length && index >= 0) {
      return (booking[index] == 2);
    }
    return true;
  }

  void autoFiller(int index, bool active) {
    if (index < booking.length && index >= 0) {
      if (booking[index] < 2) {
        booking[index] = active ? 1 : 0;
      }
    }
  }

  void _handleClick(BuildContext context, int index) {
    setState(() {
      if (index < booking.length && index >= 0) {
        if (booking[index] < 2) {
          if (booking[index] == 1) {
            booking[index] = 0;
          } else {
            booking[index] = 1;
          }
        }
      }

      /// fill out forenoon and afternoon in case of full day
      if (index == 2) {
        autoFiller(0, booking[index] == 1);
        autoFiller(1, booking[index] == 1);
      }

      /// its a full day if forenoon and afternoon is active
      if (booking[0] == 1 && booking[1] == 1 && booking[2] < 2) {
        booking[2] = 1;
      }

      /// its not full day if forenoon or afternoon is inactive
      if ((booking[0] == 0 || booking[1] == 0) && booking[2] < 2) {
        booking[2] = 0;
      }
    });

    CalendarBookingType bookingType = CalendarBookingType.none;
    if (booking[0] == 1 && (booking[1] == 0 || booking[1] == 2)) {
      bookingType = CalendarBookingType.forenoon;
    }
    if ((booking[0] == 0 || booking[0] == 2) && booking[1] == 1) {
      bookingType = CalendarBookingType.afternoon;
    }
    if ((booking[0] == 1 && booking[1] == 1) || booking[2] == 1) {
      bookingType = CalendarBookingType.fullTime;
    }
    widget.onChange(calendarDate.date, bookingType);
  }

  List<int> createOccupancyPlan(
    Map<DateTime, CalendarBookingType> period,
    CalendarDate calendarDate,
  ) {
    DateTime dateTime = calendarDate.date;
    CalendarBookingType bookingType = period.containsKey(dateTime)
        ? period[dateTime]!
        : CalendarBookingType.none;
    List<int> result = [0, 0, 0];

    if (calendarDate.bookingAm.trim().isNotEmpty &&
        calendarDate.bookingPm.trim().isEmpty) {
      result = [2, 0, 0];
    }
    if (calendarDate.bookingAm.trim().isEmpty &&
        calendarDate.bookingPm.trim().isNotEmpty) {
      result = [0, 2, 0];
    }
    if (calendarDate.bookingAm.trim().isNotEmpty &&
        calendarDate.bookingPm.trim().isNotEmpty) {
      result = [2, 2, 2];
    }

    switch (bookingType) {
      case CalendarBookingType.forenoon:
        result[0] = 1;
        break;
      case CalendarBookingType.afternoon:
        result[1] = 1;
        break;
      case CalendarBookingType.fullTime:
        result[2] = 1;
        break;
      case CalendarBookingType.none:
        break;
    }
    return result;
  }

  Widget _customButton(List<int> booking, int index, String label) {
    return Flexible(
      fit: FlexFit.loose,
      child: ElevatedButton(
          style: _buttonStyle(booking, index),
          onPressed: isDisabled(index) ? null : () => _handleClick(context, index),
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: _textColor(booking, index),
              fontSize: 20,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w400,
              decoration: isDisabled(index) ? TextDecoration.lineThrough : null,
              decorationColor: Color(0xFF13245B),
              decorationThickness: 2.0,
            ),
          ),
      ),
    );
  }

}
