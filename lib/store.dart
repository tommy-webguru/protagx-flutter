import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'event_kit.dart';
import 'event_size.dart';
import 'calendar_booking_type.dart';
import 'content.dart';
import 'event_type.dart';
import 'http_client_service.dart';
import 'package.dart';
import 'location.dart';
import 'scenario.dart';
import 'services/event_kit_service.dart';
import 'services/calendar_service.dart';
import 'services/location_service.dart';
import 'services/scenario_service.dart';
import 'time_slot.dart';

class Store with ChangeNotifier {
  Location location = Location(id:0, name: "Null Island", latitude: 0.0, longitude: 0.0, description: "Demo");
  TimeSlot timeSlot = TimeSlot(
    startTime: DateTime.now().copyWith(hour: 8, minute: 0),
    endTime: DateTime.now().copyWith(hour: 18, minute: 0),
  );
  List<Location> locations = List<Location>.empty(growable: true);
  Map<int, Scenario> eventCategories = <int, Scenario>{};
  Map<Package, EventKit> eventKits = <Package, EventKit>{};
  Map<int, String> orgFormTypes = <int, String>{};
  bool nonprofit = false;
  bool acceptTerms = false;
  bool acceptRules = false;
  Map<Package, bool> packageExpanded = {};

  EventType eventType = EventType.none;
  int participants = 0;
  Package package = Package.none;
  Map<DateTime, CalendarBookingType> period = {};

  Future<void> initStore() async {
    location = locations.isNotEmpty ? locations.elementAtOrNull(0)! : location;

    orgFormTypes = Map.from(<int, String>{
      0: 'Organisationsform wählen*',
      -1: 'Keine gemeinnützige Organisation',
      1: 'Nichtregierungsorganisation (NGO)',
      2: 'Verein (e.V.)',
      3: 'Gemeinnützige mbH',
      4: 'Initiative',
      5: 'Privatperson',
      6: 'Institutionen öffentlicher Bildungsträger',
    });

    try {
      DateTime dateTime = getLeadTime(DateTime.now(), 1);
      CalendarService service  = CalendarService(dateTime: dateTime);
      await service.fetchData();
    } catch (e) {
      debugPrint(e.toString());
    }

    await updateLocations();

    await updateScenarios();

    notifyListeners();
  }

  void updatePackageExpanded(Package key, bool value) {
    packageExpanded[key] = value;
  }

  void updateNonprofit(bool isChecked) {
    nonprofit = isChecked;
    notifyListeners();
  }

  void updateAcceptTerms(bool isChecked) {
    acceptTerms = isChecked;
    notifyListeners();
  }

  void updateAcceptRules(bool isChecked) {
    acceptRules = isChecked;
    notifyListeners();
  }

  Scenario getEventCategoryByEventTypeAndEventSize(EventType eventType, EventSize eventSize) {
    List<Scenario> list = eventCategories.values.where((i) => i.eventType == eventType && i.eventSize == eventSize).toList();
    if (list.isNotEmpty) {
      return list.elementAt(0);
    }

    return Scenario(id: 0, eventType: EventType.none, name: "", description: "", eventSize: EventSize.none);
  }

  String getOrgFormTypeById(int orgFormType) {
    if (orgFormTypes.isNotEmpty && orgFormTypes.containsKey(orgFormType)) {
      return orgFormTypes[orgFormType] ?? "";
    }

    return "Kein passender Eintrag für '$orgFormType' vorhanden.";
  }

  Scenario getEventCategoryById(int eventCategory) {
    List<Scenario> list =
        eventCategories.values.where((i) => i.id == eventCategory).toList();
    if (list.isNotEmpty) {
      return list.elementAt(0);
    }

    return Scenario(
      id: 0,
      eventType: EventType.none,
      name: "",
      description: "Lorem ipsum dolor sit amet,...",
      eventSize: EventSize.none,
    );
  }

  void setLocation(Location location) {
    this.location = Location.from(location);

    notifyListeners();
  }

  Location getLocation() {
    return locations[0];
  }

  void setTimeSlot(TimeSlot timeSlot) {
    this.timeSlot = TimeSlot.from(timeSlot);
  }

  TimeSlot getTimeSlot() {
    return timeSlot;
  }

  List<DateTime> getBlackoutDates() {
    return [
      DateTime(2024, 04, 10),
      DateTime(2024, 05, 06),
      DateTime(2024, 05, 15),
    ];
  }

  Future<List<Content>> fetchUpcomingEvents() async {
    final dateFormatter = DateFormat('yyyy-MM-dd');
    DateTime today = DateTime.now();
    List<Content> events = List<Content>.empty(growable: true);

    try {
      events = await HttpClientService().fetchUpcomingEvents();
    } catch (e) {
      // ToDo
    }

    for (int index = 0; index < 4; index++) {
      events.add(
        Content(
          title: "Platzhalter",
          headline: dateFormatter.format(today),
          body: "",
          date: DateTime(2202, 2, 22),
          url: "https://content.fair-urban-space.de",
          image: "",
        ),
      );
    }

    events.sort((a, b) => a.date.compareTo(b.date));

    return events.sublist(0, 4);
  }

  void updateEventType(EventType eventType) {
    this.eventType = eventType;
    notifyListeners();
  }

  void updateParticipants(int participants) {
    this.participants = participants;
    notifyListeners();
  }

  void updatePackage(Package package) {
    this.package = package;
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

  static DateTime getLeadTime(DateTime date, int leadTimeInMonth) {
    var year = date.year + ((date.month + leadTimeInMonth) ~/ 12);
    var month = (date.month + leadTimeInMonth) % 12;
    if (month == 0) month = 12;
    var day = date.day;

    // Adjust day if the result is an invalid date, e.g., adding a month to January 31st
    if (day > 28) {
      day = min(day, DateTime(year, month + leadTimeInMonth, 0).day);
    }

    return DateTime(year, month, day, date.hour, date.minute, date.second, date.millisecond, date.microsecond);
  }

  bool hasLocations() {
    return locations.isNotEmpty;
  }

  bool hasScenarios() {
    return eventCategories.values.isNotEmpty;
  }

  Future<List<Location>> updateLocations() async {
    try {
      final service = LocationService();
      locations = await service.fetchData();

      if (locations.isNotEmpty) {
        location = locations.first;
      } else {
        // Handle the case where no locations were loaded,
        // perhaps set location to a default value or leave it as is.
        // This depends on your application logic.
        // Currently, it would retain the previous value of 'location'.
      }

      return locations;
    } on Exception catch (e) {
      print("###### updateLocations Store Exception: $e");
      return List<Location>.empty();
    }
  }

  Future<void> updateScenarios() async {
    if (location.id > 0) {
      try {
        final service = ScenarioService(location: location);
        List<Scenario> scenarios = await service.fetchData();

        eventCategories = <int, Scenario>{};

        for (Scenario scenario in scenarios) {
          eventCategories[scenario.id] = Scenario(
            id: scenario.id,
            eventType: scenario.eventType,
            name: scenario.name,
            description: scenario.description,
            eventSize: scenario.eventSize,
          );
        }
      } on Exception catch (e) {
        print("###### $e");
      }
    }
  }
}
