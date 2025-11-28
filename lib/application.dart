
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import 'calendar_booking_type.dart';
import 'category.dart';
import 'event_size.dart';
import 'package.dart';
import 'scenario.dart';
import 'booking_file.dart';
import 'event_type.dart';
import 'location.dart';
import 'market_type.dart';
import 'product.dart';
import 'process_status.dart';
import 'time_slot.dart';

class Application {
  String uuid = const Uuid().v1();
  Location location = Location(
    id: 0,
    name: "Null Island",
    latitude: 0.0,
    longitude: 0.0,
    description: "Demo",
  );
  TimeSlot timeSlot = TimeSlot(startTime: DateTime(0), endTime: DateTime(0));
  List<Product> order = [];
  EventType eventType = EventType.none;
  EventSize eventSize = EventSize.none;
  int eventCategory = 0;
  int currentPage = 0;
  MarketType marketType = MarketType.none;
  int orgFormType = 0;
  Package package = Package.none;
  List<BookingFile> files = [];
  String title = "";
  String eventDescription = "";
  String service = "";
  String other = "";
  double total = 0.0;
  DateTime bookingTime = DateTime.now();
  String bookingNumber = const Uuid().v1();
  ProcessingStatus processingStatus = ProcessingStatus.none;
  String userId = "";
  String email = "";
  bool nonprofit = false;
  DateTime modify = DateTime.now();
  Map<DateTime, CalendarBookingType> period = {};
  int participants = 0;
  double assembly = 2.5;
  double dismantling = 1;

  Application({required this.uuid});

  void setNonprofit(bool nonprofit) {
    this.nonprofit = nonprofit;
  }

  void setTitle(String title) {
    this.title = title;
  }

  void setEventDescription(String eventDescription) {
    this.eventDescription = eventDescription;
  }

  void setService(String service) {
    this.service = service;
  }

  void setOther(String other) {
    this.other = other;
  }

  void setCurrentPage(int currentPage) {
    this.currentPage = currentPage;
  }

  void setBookingFiles(List<BookingFile> files) {
    this.files = files;
  }

  void setProcessingStatus(ProcessingStatus processingStatus) {
    this.processingStatus = processingStatus;
  }

  void setUserId(String userId) {
    this.userId = userId;
  }

  void setEmail(String email) {
    this.email = email;
  }

  void setBookingTime(DateTime bookingTime) {
    this.bookingTime = bookingTime;
  }

  void setPackage(Package package) {
    this.package = package;
  }

  void setMarketType(MarketType marketType) {
    this.marketType = marketType;
  }

  void setOrgFormType(int orgFormType) {
    this.orgFormType = orgFormType;
  }

  void setEventType(EventType eventType) {
    this.eventType = eventType;
  }

  void setEventSize(EventSize eventSize) {
    this.eventSize = eventSize;
  }

  void setEventCategory(Scenario scenario) {
    eventCategory = scenario.id;
  }

  void setLocation(Location location) {
    this.location = Location.from(location);
  }

  void setTotal(double total) {
    this.total = total;
  }

  void setParticipants(int participants) {
    this.participants = participants;
  }

  void setCalendarPeriod(Map<DateTime, CalendarBookingType> period) {
    this.period = Map.from(period);
  }

  void setOrder(List<Product> order) {
    this.order.clear();

    var list = List.generate(order.length, (i) => Product.from(order[i]));

    for (Product position in list) {
      this.order.add(position);
    }
  }

  void setBookingNumber(String bookingNumber) {
    this.bookingNumber = bookingNumber;
  }

  void setModify(DateTime modify) {
    this.modify = modify;
  }

  Map<int, Product> getOrder() {
    Map<int, Product> map = {};

    for (Product position in order) {
      map[position.id] = Product.from(position);
    }

    return map;
  }

  void setTimeSlot(TimeSlot timeSlot) {
    var tmp = TimeSlot.from(timeSlot);
    this.timeSlot.startTime = tmp.startTime;
    this.timeSlot.endTime = tmp.endTime;
  }

  List<Product> getMandatoryPositionsWithCounter() {
    return order.where((i) {
      return i.counter > 0 &&
          i.category == Category.Pflicht &&
          (i.packages.isEmpty || i.packages.contains(package));
    }).toList();
  }

  List<Product> getMandatoryPositionsWithCounterAndWithoutPackages() {
    return order.where((i) {
      return i.counter > 0 &&
          i.category == Category.Pflicht &&
          i.packages.isEmpty;
    }).toList();
  }

  List<Product> getOptionalPositionsWithCounter() {
    return order.where((i) {
      return i.counter > 0 &&
          i.category != Category.Auswahl;
    }).toList();
  }

  List<Product> getPositionsWithCounter() {
    return order.where((i) {
      return i.counter > 0 &&
          (i.packages.isEmpty || i.packages.contains(package));
    }).toList();
  }

  List<Product> getPositionsByPackage(Package package) {
    return order
        .where(
          (i) => i.category == Category.Auswahl && i.packages.contains(package),
        )
        .toList();
  }

  double getPackageTotal() {
    double total = 0.0;

    List<Product> list = getPositionsByPackage(package);
    for (Product position in list) {
      total += position.price * position.counter;
    }

    return total;
  }

  List<Map<String, dynamic>> mapPeriodToSlotList(
    Map<DateTime, CalendarBookingType> period,
  ) {
    // Mapping von Enum zu String
    const slotMap = {
      CalendarBookingType.forenoon: 'half_am',
      CalendarBookingType.afternoon: 'half_pm',
      CalendarBookingType.fullTime: 'full_day',
    };

    return period.entries
        .where((entry) => slotMap.containsKey(entry.value))
        .map(
          (entry) => {
            'date': DateFormat('yyyy-MM-dd').format(entry.key),
            'startTime': entry.key.toIso8601String(),
            'endTime': entry.key.toIso8601String(),
            'slotType': slotMap[entry.value],
          },
        )
        .toList();
  }

  static Map<DateTime, CalendarBookingType> slotListToMapPeriod(
      List<dynamic> jsonList,
      ) {
    // Mapping von String zu Enum
    const slotMap = {
      'half_am': CalendarBookingType.forenoon,
      'half_pm': CalendarBookingType.afternoon,
      'full_day': CalendarBookingType.fullTime,
    };

    return {
      for (final slot in jsonList)
        DateFormat('yyyy-MM-dd').parse(slot['date'] as String):
        slotMap[slot['slotType']] ?? CalendarBookingType.fullTime
    };
  }

  factory Application.fromJson(Map<String, dynamic> json) {
    try {
      int nonprofit = json['nonprofit'] ?? 0;

      var rawOrderList = json['items'];
      List<dynamic> orderList = (rawOrderList is List) ? rawOrderList : [];
      List<Product> positions = orderList
         .map((i) => Product.fromJson(i))
         .toList();

      var rawFileList = json['files'];
      List<dynamic> fileList = (rawFileList is List) ? rawFileList : [];
      List<BookingFile> files = fileList
          .map((i) => BookingFile.fromJSON(i))
          .toList();

      ProcessingStatus processingStatus = ProcessingStatus.none;
      String processingStatusValue = json['status'] ?? '';
      for (var status in ProcessingStatus.values) {
        if (status.value == processingStatusValue) {
          processingStatus = status;
        }
      }

      int id = int.parse("${json['scenario_id'] ?? json['booked_scenario_id'] ?? "0"}");
      Scenario scenario = Scenario(id: id, name: '', description: '', eventSize: EventSize.none, eventType: EventType.none);

      var rawSlotList = json['booking_time_slots'];
      List<dynamic> slotList = (rawFileList is List) ? rawSlotList : [];

      Application application = Application(uuid: json['uuid'] ?? const Uuid().v1());
      application.setLocation(Location(id: json['location_id'] ?? 0, latitude: 0, longitude: 0, description: '', name: ''));
      application.setTimeSlot(TimeSlot.fromJson(json['timeSlot'] ?? {}));
      application.setOrder(positions);
      application.setEventType(EventType.values.byName(json['eventType'] ?? 'none'));
      application.setEventSize(EventSize.values.byName(json['eventSize'] ?? 'none'));
      application.setEventCategory(scenario);
      application.setCurrentPage(int.parse("${json['current_page'] ?? '0'}"));
      application.setMarketType(
        MarketType.values.byName(json['vhp_market_type'] ?? 'none'),
      );
      application.setOrgFormType(int.parse("${json['orgform_type'] ?? "0"}"));
      application.setPackage(Package.values.byName(json['package'] ?? 'none'));
      application.setBookingFiles(files);
      application.setTitle(json['title'] ?? '');
      application.setEventDescription(json['eventDescription'] ?? "");
      application.setService(json['service']);
      application.setOther(json['other']);
      application.setTotal(double.parse("${json['total'] ?? 0.0}"));
      application.setBookingTime(DateTime.parse("${json['bookingTime'] ?? DateTime.now()}"));
      application.setBookingNumber(json['bookingNumber']);
      application.setProcessingStatus(processingStatus);
      application.setUserId(json['user_id']);
      application.setEmail(json['email']);
      application.setParticipants(int.parse("${json['participants'] ?? "0"}"));
      application.setModify(DateTime.parse("${json['modify'] ?? DateTime.now()}"));
      application.setNonprofit(nonprofit == 1 ? true : false);
      application.setCalendarPeriod(slotListToMapPeriod(slotList));

      return application;
    } catch (e) {
      print ("############ $e");
      print(json);
    }

    return Application(uuid: const Uuid().v1());
  }

  // Map<String, dynamic> toJson() => {
  //   "organization_id": "string",
  //   "title": "string",
  //   "status": "draft",
  //   'uuid': uuid,
  //   'location': location,
  //   'timeSlot': timeSlot,
  //   'order': order,
  //   'event_type': eventType.name,
  //   'eventCategory': eventCategory,
  //   'currentPage': currentPage,
  //   'vhp_market_type': marketType.name,
  //   'vhp_participants': participants,
  //   'vhp_event_size': eventSize.name,
  //   "tenant_id": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
  //   'orgFormType': orgFormType,
  //   'vhp_package': package.name,
  //   'files': files,
  //   'eventDescription': eventDescription,
  //   'service': service,
  //   'other': other,
  //   'total': total,
  //   'bookingTime': bookingTime.toString(),
  //   'bookingNumber': bookingNumber,
  //   'processingStatus': processingStatus.value,
  //   'user_id': userId,
  //   'email': email,
  //   'nonprofit': nonprofit,
  //   'booking_time_slots': mapPeriodToSlotList(period),
  // };

  Map<String, dynamic> toJson() => {
    "uuid": uuid,
    "user_id": userId,
    "organization_id": "6b3fe876-3d8c-11f0-b783-9c6b003e961c",
    "tenant_id": "8d98e352-365f-11f0-8dea-d515ea57f3bd",
    "external_id": "string",
    "location_id": location.id,
    "bookingNumber": bookingNumber,
    "email": email,
    "title": title,
    "description": "",
    "status": processingStatus.value,
    "package": package.name,
    "eventType": eventType.name,
    "eventCategory": eventCategory,
    "vhp_market_type": marketType.name,
    "nonprofit": nonprofit,
    "participants": participants,
    "eventSize": eventSize.name,
    "eventDescription": eventDescription,
    "eventEvaluation": "", // is filled out by the AI
    "orgform_type": 1,
    "service": service,
    "bookingTime": bookingTime.toString(),
    "total": total,
    "editor": "string",
    "other": other,
    "modify": bookingTime.toString(),
    "current_page": currentPage,
    'booking_time_slots': mapPeriodToSlotList(period),
    "timeSlot": timeSlot,
    "spaces": [
      {
        "area_name": "string",
        "scenario_type": "market",
        "reference_lat": 0,
        "reference_lng": 0,
      },
    ],
    "items": order,
    "files": files,
  };
}
