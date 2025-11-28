import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import 'application.dart';
import 'event_size.dart';
import 'event_type.dart';
import 'http_client_service.dart';
import 'location.dart';
import 'product.dart';
import 'process_status.dart';
import 'scenario.dart';
import 'services/product_service.dart';
import 'time_slot.dart';
import 'update_booking.dart';
import 'user.dart';

class History with ChangeNotifier {
  Application application = Application(uuid: const Uuid().v1());
  List<Application> items = [];

  void addToHistory(Application item) {
    if (!items.contains(item)) {
      items.add(item);
      notifyListeners();
    }
  }

  void removeFromHistory(Application item) {
    items.remove(item);
    notifyListeners();
  }

  void setHistory(Application item) {
    application = item;
  }

  Application getHistory() {
    return application;
  }

  Application getApplicationById(String uid) {
    Application application = Application(uuid: const Uuid().v1());

    for(Application item in items) {
      if (item.uuid == uid) {
        application = Application(uuid: item.uuid);
        application.setLocation(Location.from(item.location));
        application.setEventType(item.eventType);
        application.setEventSize(item.eventSize);
        application.setParticipants(item.participants);
        application.setCalendarPeriod(item.period);
        application.setEventCategory(Scenario(
          id: item.eventCategory,
          eventType: EventType.none,
          name: "",
          description: "Lorem ipsum dolor sit amet,...",
          eventSize: EventSize.none,
        ));
        application.setTimeSlot(item.timeSlot);
        application.setMarketType(item.marketType);
        application.setOrgFormType(item.orgFormType);
        application.setOrder(item.order.toList());
        application.setPackage(item.package);
        application.setBookingTime(item.bookingTime);
        application.setBookingFiles(item.files.toList());
        application.setEventDescription(item.eventDescription);
        application.setTitle(item.title);
        application.setService(item.service);
        application.setOther(item.other);
        application.setTotal(item.total);
        application.setCurrentPage(item.currentPage);
        application.setProcessingStatus(item.processingStatus);
        application.setUserId(item.userId);
        application.setEmail(item.email);
        application.setNonprofit(item.nonprofit);
        break;
      }
    }

    return application;
  }

  Future<List<Product>> updatePositions(Application application) async {
    Map<int, Product> positions = application.getOrder();
    Scenario scenario = Scenario(
      id: application.eventCategory,
      eventType: EventType.none,
      name: "",
      description: "Lorem ipsum dolor sit amet,...",
      eventSize: EventSize.none,
    );

    try {
      final service = ProductService(scenario: scenario);
      List<Product> assets = await service.fetchData();

      positions.forEach((key, value) {
        assets.asMap().forEach((index, position) {
          if (positions.containsKey(position.id)) {
            assets[index] = position.copyWith(counter: positions[position.id]!.counter);
          }
        });
      });

      if (assets.isNotEmpty) {
        positions = <int, Product>{};
        for (Product position in assets) {
          positions[position.id] = Product.from(position);
        }
      }
    } on Exception catch (e) {
      print("###### $e");
    }

    return positions.values.toList();
  }

  List<TimeSlot> getTimeslots() {
    List<TimeSlot> slots = [];

    for(Application item in items) {
      slots.add(item.timeSlot);
    }

    return slots;
  }

  List<DateTime> getBookedDays() {
    List<DateTime> dates = [];

    for(Application item in items) {
      dates.addAll(getDaysInBetween(item.timeSlot.startTime, item.timeSlot.endTime));
    }

    return dates;
  }

  /// In Dart you can set more than. 30 days, DateTime will do the trick
  List<DateTime> getDaysInBetween(DateTime startDate, DateTime endDate) {
    List<DateTime> days = [];
    for (int i = 0; i <= endDate.difference(startDate).inDays; i++) {
      days.add( DateTime( startDate.year, startDate.month, startDate.day + i) );
    }
    return days;
  }

  Duration? calcOverlap(TimeSlot r1, TimeSlot r2) {
    DateTime start = r1.startTime;
    if (r2.startTime.isAfter(start)) {
      start = r2.startTime;
    }
    DateTime end = r1.endTime;
    if (r2.endTime.isBefore(end)) {
      end = r2.endTime;
    }
    if (end.isBefore(start)) {
      return null;
    } else {
      return end.difference(start);
    }
  }

  Future<List<Application>> fetchHistory(User user) async {
    items.removeWhere((item) => item.userId != user.uuid);

    List<Application> bookings = await HttpClientService().fetchBookings(user);

    if (items.isNotEmpty) {
      for (Application booking in bookings) {
        bool found = false;
        for (Application item in items) {
          if (booking.bookingNumber.compareTo(item.bookingNumber) == 0) {
            found = true;
            break;
          }
        }
        if (!found) {
          items.add(booking);
        }
      }
    } else {
      items.addAll(bookings);
    }

    items.sort((a, b) {
      return b.bookingTime.compareTo(a.bookingTime);
    });


    return items;
  }

  Future<List<Application>> fetchAllBookings(User user, ProcessingStatus status, int skip, int limit) async {
    List<Application> items = [];

    if (user.roles.contains(UserRole.admin) || true) {
      items = await HttpClientService().fetchAllBookings(status, skip, limit);
    }

    return items.toList();
  }

  Future<bool> updateBookings(String uuid, UpdateBooking updateBooking) async {
    try {
      await HttpClientService().updateBookings(uuid, updateBooking);
    } catch (e) {
      return false;
    }

    return true;
  }

  Future<bool> sendEmail(String uuid, ProcessingStatus status) async {
    try {
      await HttpClientService().sendEmail(uuid, status);
    } catch (e) {
      print("######### sendEmail Error $e");
      return false;
    }

    return true;
  }

  bool areBookingsAvailable(User user) {
    items.removeWhere((item) => item.userId != user.uuid);

    return items.isNotEmpty;
  }
}