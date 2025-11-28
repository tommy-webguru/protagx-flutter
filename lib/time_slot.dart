import 'package:intl/intl.dart';

import 'calendar_booking_type.dart';

class TimeSlot {
  late DateTime startTime;
  late DateTime endTime;

  TimeSlot({required this.startTime, required this.endTime});

  factory TimeSlot.from(TimeSlot objectA){
    return TimeSlot(
      startTime: objectA.startTime,
      endTime: objectA.endTime,
    );
  }

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
        startTime: DateTime.parse("${json['startTime'] ?? DateTime.now()}"),
        endTime: DateTime.parse("${json['endTime'] ?? DateTime.now()}"),
    );
  }

  Map<String, dynamic> toJson() => {
    'startTime': DateFormat('yyyy-MM-dd HH:mm').format(startTime),
    'endTime': DateFormat('yyyy-MM-dd HH:mm').format(endTime),
  };

  static DateTime applyStartTime(DateTime date, CalendarBookingType type) {
    switch (type) {
      case CalendarBookingType.forenoon:
      case CalendarBookingType.fullTime:
        return DateTime(date.year, date.month, date.day, 8, 0);
      case CalendarBookingType.afternoon:
        return DateTime(date.year, date.month, date.day, 15, 0);
      case CalendarBookingType.none:
        return DateTime(date.year, date.month, date.day);
    }
  }

  static DateTime applyEndTime(DateTime date, CalendarBookingType type) {
    switch (type) {
      case CalendarBookingType.forenoon:
        return DateTime(date.year, date.month, date.day, 12, 0);
      case CalendarBookingType.afternoon:
      case CalendarBookingType.fullTime:
        return DateTime(date.year, date.month, date.day, 19, 0);
      case CalendarBookingType.none:
        return DateTime(date.year, date.month, date.day);
    }
  }

  static TimeSlot? extractTimeSlot(Map<DateTime, CalendarBookingType> period) {
    if (period.isEmpty) return null;

    // Sort the dates
    final sortedDates = period.keys.toList()..sort();

    final DateTime firstDate = sortedDates.first;
    final DateTime lastDate = sortedDates.last;

    final CalendarBookingType startType = period[firstDate] ?? CalendarBookingType.none;
    final CalendarBookingType endType = period[lastDate] ?? CalendarBookingType.none;

    return TimeSlot(
      startTime: applyStartTime(firstDate, startType),
      endTime: applyEndTime(lastDate, endType),
    );
  }
}