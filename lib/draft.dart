import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import 'calendar_date.dart';
import 'package.dart';
import 'calendar_booking_type.dart';
import 'event_size.dart';
import 'application.dart';
import 'event_type.dart';

class Draft with ChangeNotifier {
  Application application = Application(uuid: const Uuid().v1());
  List<Application> items = [];
  EventType eventType = EventType.none;
  EventSize eventSize = EventSize.none;
  Package package = Package.none;
  int participants = 0;
  Map<DateTime, CalendarBookingType> period = {};
  String anchor = "";

  String getAnchor() {
    return anchor;
  }

  void setAnchor(String anchor) {
    this.anchor = anchor;
  }

  void resetAnchor() {
    anchor = "";
  }

  bool hasAnchor() {
    return anchor.isNotEmpty;
  }

  void removeFromDraft(Application item) {
    items.remove(item);
    notifyListeners();
  }

  void setDraft(Application item) {
    application = item;
  }

  Application getDraft() {
    return application;
  }

  void updateEventType(EventType eventType) {
    this.eventType = eventType;
    notifyListeners();
  }

  void updateEventSize(EventSize eventSize) {
    this.eventSize = eventSize;
    notifyListeners();
  }

  void updateEventPackage(Package package) {
    this.package = package;
    notifyListeners();
  }

  void updateParticipants(int participants) {
    this.participants = participants;
    notifyListeners();
  }

  void updateCalendarPeriod(DateTime dateTime, CalendarBookingType bookingType) {
    if (CalendarBookingType.none == bookingType) {
      period.remove(dateTime);
    } else {
      period[dateTime] = bookingType;
    }
    notifyListeners();
  }

  void resetCalendarPeriod() {
    period.clear();
    notifyListeners();
  }

  void retainOnlyDatesInList(List<CalendarDate> allowedDates) {
    final allowedDateSet = allowedDates.map((e) => e.date).toSet();
    period.removeWhere((date, _) => !allowedDateSet.contains(date));
  }
}