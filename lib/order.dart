import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import 'category.dart';
import 'event_kit.dart';
import 'package.dart';
import 'process_status.dart';
import 'application.dart';
import 'booking_file.dart';
import 'calendar_booking_type.dart';
import 'event_size.dart';
import 'event_type.dart';
import 'location.dart';
import 'market_type.dart';
import 'product.dart';
import 'scenario.dart';
import 'services/event_kit_service.dart';
import 'services/product_service.dart';
import 'time_slot.dart';

class Order with ChangeNotifier {
  String uuid = const Uuid().v1();
  Location location = Location(id:0, name: "Null Island", latitude: 0.0, longitude: 0.0, description: "Coming soon...");
  EventType eventType = EventType.none;
  int eventCategory = 0;
  TimeSlot timeSlot = TimeSlot(startTime: DateTime.now().copyWith(hour: 8, minute: 0), endTime: DateTime.now().copyWith(hour: 18, minute: 0));
  MarketType marketType = MarketType.none;
  int orgFormType = 0;
  Map<int, Product> positions = <int, Product>{};
  Package package = Package.none;
  List<BookingFile> files = List<BookingFile>.empty(growable: true);
  String title = "";
  String eventDescription = "";
  String service = "";
  String other = "";
  bool nonprofit = false;
  Map<DateTime, CalendarBookingType> period = {};
  int participants = 0;
  ProcessingStatus processingStatus = ProcessingStatus.none;
  bool readCancellationPolicy = false;

  Map<int, String> orgFormTypes = <int, String>{};
  Map<int, Scenario> eventCategories = <int, Scenario>{};
  Map<Package, EventKit> eventKits = {};

  void initOrder(Application application, Map<int, Scenario> eventCategories) async {
    uuid = application.uuid;
    location = Location.from(application.location);
    eventType = application.eventType;
    eventCategory = application.eventCategory;
    timeSlot = TimeSlot.from(application.timeSlot);
    marketType = application.marketType;
    orgFormType = application.orgFormType;
    positions = application.getOrder();
    package = application.package;
    files = List<BookingFile>.from(application.files);
    title = application.title;
    eventDescription = application.eventDescription;
    service = application.service;
    other = application.other;
    nonprofit = application.nonprofit;
    this.eventCategories = eventCategories;
    participants = application.participants;
    period = Map.from(application.period);
    processingStatus = application.processingStatus;
    readCancellationPolicy = false;

    // positions = positions.isEmpty ? Map.from(<int, Product>{
    //   1: Product(id: 1, category: Category.Pflicht, packages: [], title: "Demo Bühne Klein", description: "(15x15m)", price: 120.00, counter: 4, min: 1, max: 10, assembly: 2, dismantling: 1),
    //   2: Product(id: 2, category: Category.Pflicht, packages: [], title: "Demo Straßenabsperrung", description: "Mannheimer Gitter (2,5 m Breite (1,10 Höhe) x 28 = 70m)", price: 700.00, counter: 1, min: 1, max: 10, assembly: 2, dismantling: 1),
    //   3: Product(id: 3, category: Category.Pflicht, packages: [], title: "Demo Tensatoren", description: "(Durchschnitt 15), 2m breit", price: 15.00, counter: 5, min: 1, max: 10, assembly: 2, dismantling: 1),
    //   4: Product(id: 4, category: Category.Pflicht, packages: [], title: "Demo Reinigung Veranstaltungsfläche", description: "durch Veranstalter, oder i.A.", price: 15.00, counter: 1, min: 1, max: 10, assembly: 2, dismantling: 1),
    //   5: Product(id: 5, category: Category.Zusatz, packages: [], title: "Demo Barhocker", description: "(0,4m x 0,4m x 0,8m)", price: 12.00, counter: 0, min: 0, max: 10, assembly: 2, dismantling: 1),
    //   6: Product(id: 6, category: Category.Zusatz, packages: [], title: "Demo Stuhl", description: "(Standard-Klappstuhl)", price: 5.00, counter: 0, min: 0, max: 10, assembly: 2, dismantling: 1),
    //   7: Product(id: 7, category: Category.Zusatz, packages: [], title: "Demo Biergarnitur Standard", description: "(1 Tisch, 2 Bänke: 2,0m x 0,6m (Bank: 0,3) x 0,7m)", price: 15.00, counter: 0, min: 0, max: 10, assembly: 2, dismantling: 1),
    //   8: Product(id: 8, category: Category.Service, packages: [], title: "Demo Schuko", description: "", price: 500, counter: 0, min: 0, max: 10, assembly: 2, dismantling: 1),
    //   9: Product(id: 9, category: Category.Service, packages: [], title: "Demo Starkstrom", description: "", price: 800, counter: 0, min: 0, max: 10, assembly: 2, dismantling: 1),
    //   10: Product(id: 10, category: Category.Auswahl, packages: [Package.S], title: "AAA, 1", description: "aaa", price: 10, counter: 2, min: 2, max: 2, assembly: 2, dismantling: 1),
    //   11: Product(id: 11, category: Category.Auswahl, packages: [Package.S,Package.M], title: "BBB, 1 oder 2", description: "bbb", price: 10, counter: 2, min: 2, max: 2, assembly: 2, dismantling: 1),
    //   12: Product(id: 12, category: Category.Auswahl, packages: [Package.S,Package.M,Package.L], title: "CCC, 1, 2 oder 3", description: "ccc", price: 10, counter: 2, min: 0, max: 10, assembly: 2, dismantling: 1),
    //   13: Product(id: 13, category: Category.Auswahl, packages: [Package.M], title: "DDD, 2", description: "ddd", price: 10, counter: 2, min: 2, max: 2, assembly: 2, dismantling: 1),
    //   14: Product(id: 14, category: Category.Auswahl, packages: [Package.M], title: "EEE, 2", description: "eee", price: 10, counter: 2, min: 2, max: 2, assembly: 2, dismantling: 1),
    //   15: Product(id: 15, category: Category.Auswahl, packages: [Package.M,Package.L], title: "FFF, 2 oder 3", description: "fff", price: 10, counter: 2, min: 2, max: 6, assembly: 2, dismantling: 1),
    //   16: Product(id: 16, category: Category.Auswahl, packages: [Package.M,Package.L], title: "GGG, 2 oder 3", description: "ggg", price: 10, counter: 2, min: 2, max: 2, assembly: 2, dismantling: 1),
    //   17: Product(id: 17, category: Category.Auswahl, packages: [Package.L], title: "HHH, 3", description: "hhh", price: 10, counter: 2, min: 2, max: 6, assembly: 2, dismantling: 1),
    //   18: Product(id: 18, category: Category.Auswahl, packages: [Package.L], title: "III, 3", description: "iii", price: 10, counter: 2, min: 2, max: 2, assembly: 2, dismantling: 1),
    // }) : positions;

    // preselect package based on event category size
    EventSize eventSize = getEventCategory().eventSize;
    Package packageBasedOnEvent = Package.none;
    switch(eventSize) {
      case EventSize.small:
        packageBasedOnEvent = Package.S;
        break;
      case EventSize.medium:
        packageBasedOnEvent = Package.M;
        break;
      case EventSize.large:
        packageBasedOnEvent = Package.L;
        break;
      default:
        break;
    }

    eventKits = await getAvailableEventKits(getEventCategory());
  }

  void removeFromPlatformFiles(BookingFile item) {
    files.remove(item);
    notifyListeners();
  }

  void updateBookingFiles(List<BookingFile> files) {

    this.files.addAll(files);

    final reverseOrder = this.files.reversed;
    final result = reverseOrder.take(5).toList();

    this.files = result.reversed.toList();

    notifyListeners();
  }

  void updateEventDescription(String eventDescription) {
    this.eventDescription = eventDescription;
  }

  void updateTitle(String title) {
    this.title = title;
  }

  void updateService(String service) {
    this.service = service;
  }

  void updateOther(String other) {
    this.other = other;
  }

  void updatePosition(int key, int counter) async {
    if (positions.containsKey(key)) {
      positions.update(key, (position) => position.copyWith(counter: counter));
    }
    notifyListeners();
  }

  void updateMarketType(MarketType marketType) {
    this.marketType = marketType;
    notifyListeners();
  }

  void updateNonprofit(bool nonprofit) {
    this.nonprofit = nonprofit;
    notifyListeners();
  }

  void updateOrgFormType(int orgFormType) {
    this.orgFormType = orgFormType;
    notifyListeners();
  }

  void updatePackage(Package package) {
    this.package = package;
    notifyListeners();
  }

  Future<void> updateEventCategory(Scenario scenario, bool updateCounter) async {
    eventCategory = scenario.id;

    try {
      final service = ProductService(scenario: scenario);
      List<Product> assets = await service.fetchData();

      if (updateCounter) {
        positions.forEach((key, value) {
          assets.asMap().forEach((index, position) {
            if (positions.containsKey(position.id)) {
              assets[index] = position.copyWith(counter: positions[position.id]!.counter);
            }
          });
        });
      }

      eventKits = await getAvailableEventKits(scenario);

      List<DateTime> days = getDaysInBetween(timeSlot.startTime, timeSlot.endTime);

      if (assets.isNotEmpty) {
        positions = <int, Product>{};
        for (Product position in assets) {
          positions[position.id] = position.copyWith(price: position.price * days.length);
        }
      }
    } on Exception catch (e) {
      print("###### $e");
    }

    // preselect package based on event category size
    EventSize eventSize = getEventCategory().eventSize;
    Package packageBasedOnEvent = Package.none;
    switch(eventSize) {
      case EventSize.small:
        packageBasedOnEvent = Package.S;
        break;
      case EventSize.medium:
        packageBasedOnEvent = Package.M;
        break;
      case EventSize.large:
        packageBasedOnEvent = Package.L;
        break;
      default:
        break;
    }

    List<Package> packages = getPackages();
    if (packages.isNotEmpty) {
      // if (package == Package.none) {
      //   package = packages.contains(packageBasedOnEvent) ? packageBasedOnEvent : packages.first;
      // } else {
      //   package = packages.contains(package) ? package : packages.first;
      // }
      package = packages.contains(package) ? package : Package.none;
    } else {
      package = Package.none;
    }

    notifyListeners();
  }

  List<Scenario> getEventCategories() {
    final categories = eventCategories.values.where((i) => i.eventType == eventType).toList();

    categories.sort((a, b) => a.eventSize.index.compareTo(b.eventSize.index));

    return categories;
  }

  Scenario getEventCategory() {
    List<Scenario> list = eventCategories.values.where((i) => i.id == eventCategory).toList();
    if (list.isNotEmpty) {
      return list.elementAt(0);
    }

    return Scenario(id: 0, eventType: EventType.none, name: "Demo", description: "Wird geladen...", eventSize: EventSize.none);
  }

  EventSize getEventSizeByParticipants(int participants) {
    switch(participants) {
      case 20:
        return EventSize.small;
      case 50:
        return EventSize.small;
      case 200:
        return EventSize.medium;
      case 500:
        return EventSize.large;
      case 1000:
        return EventSize.large;
    }
    return EventSize.none;
  }

  Scenario getEventCategoryByEventTypeAndEventSize(EventType eventType, EventSize eventSize) {
    List<Scenario> list = eventCategories.values.where((i) => i.eventType == eventType && i.eventSize == eventSize).toList();
    if (list.isNotEmpty) {
      return list.elementAt(0);
    }

    return Scenario(id: 0, eventType: EventType.none, name: "", description: "", eventSize: EventSize.none);
  }

  // <path id="prod_1_im-_10233-1"...
  // <path id="stand_13_ml-15001-13"...
  // <path id="prefix-sku-counter"...
  Product getProduct(String index) {
    String skuPattern = "";
    var tokens = index.replaceAll("_", "-").split("-");

    if (tokens.length > 2) {
      skuPattern = tokens[tokens.length - 2];
    }

    skuPattern = skuPattern.replaceAll(RegExp(r'[^0-9]'), '');

    List<Product> products = List<Product>.empty(growable: true);
    products.addAll(positions.values.where((i) => i.category == Category.Auswahl && i.packages.contains(package)).toList());
    products.addAll(positions.values.where((i) => i.category != Category.Auswahl).toList());

    List<Product> list = products.where((i) => i.sku > 0 && i.sku.toString().startsWith(skuPattern)).toList();
    if (list.isNotEmpty) {
      return list.elementAt(0);
    }

    return Product(id: 0, sku: 0, category: Category.Pflicht, packages: [], title: index, description: "Test Product", price: 0.0, counter: 0, unit: "Stück", min: 0, max: 0, assembly: 0, dismantling: 0, icon: "", image: "");
  }

  List<Product> getPositionsWithoutPackageByCategory(Category category) {
    return positions.values.where((i) => i.category == category && i.packages.isEmpty).toList();
  }

  List<Product> getPositionsWithPackage() {
    return positions.values.where((i) => i.category == Category.Auswahl && i.packages.isNotEmpty).toList();
  }

  List<Product> getPositionsByPackage(Package package) {
    return positions.values.where((i) => i.category == Category.Auswahl && i.packages.contains(package)).toList();
  }

  List<Package> getPackages() {
    List<Product> list = positions.values.where((i) => i.category == Category.Auswahl && i.packages.isNotEmpty).toList();
    List<Package> items = [];

    for(Product position in list) {
      items.addAll(position.packages);
    }

    final packages = items.toSet().toList(); // Remove duplicates
    packages.sort((a, b) => a.index.compareTo(b.index)); // Sort by enum index

    return packages;
  }

  List<Product> getMandatoryPositionsWithCounter() {
    return positions.values.where((i) {
      return i.counter > 0 && i.category == Category.Pflicht;
    }).toList();
  }

  List<Product> getMandatoryPositionsWithCounterAndWithoutPackages() {
    return positions.values.where((i) {
      return i.counter > 0 && i.category == Category.Pflicht && i.packages.isEmpty;
    }).toList();
  }

  List<Product> getOptionalPositionsWithCounter() {
    return positions.values.where((i) {
      return i.counter > 0 && i.category != Category.Pflicht && (i.packages.isEmpty);
    }).toList();
  }

  List<Product> getPositionsWithCounter() {
    return positions.values.where((i) {
      return i.counter > 0 && (i.packages.isEmpty || i.packages.contains(package));
    }).toList();
  }

  bool hasPositions() {
    return positions.values.isNotEmpty;
  }

  double getPackageTotal() {
    double total = 0.0;

    if (eventKits.containsKey(package)) {
      total = eventKits[package]!.price;
    }

    return total;
  }

  double getPackageTotalByPackage(Package package) {
    double total = 0.0;

    if (eventKits.containsKey(package)) {
      total = eventKits[package]!.price;
    }

    return total;
  }

  double getAssemblyTotal() {
    double total = 0.0;

    if (eventKits.containsKey(package)) {
      total = eventKits[package]!.assembly;
    }

    List<Product> products = positions.values.where((i) {
      return i.counter > 0 && i.packages.isEmpty;
    }).toList();

    for (Product product in products) {
      total = product.assembly > total ? product.assembly : total;
    }

    return 2.5;// total;
  }

  double getDismantlingTotal() {
    double total = 0.0;

    if (eventKits.containsKey(package)) {
      total = eventKits[package]!.dismantling;
    }

    List<Product> products = positions.values.where((i) {
      return i.counter > 0 && i.packages.isEmpty;
    }).toList();

    for (Product product in products) {
      total = product.dismantling > total ? product.dismantling : total;
    }

    return 1.0; //total;
  }

  /// In Dart you can set more than. 30 days, DateTime will do the trick
  List<DateTime> getDaysInBetween(DateTime startDate, DateTime endDate) {
    List<DateTime> days = [];
    for (int i = 0; i <= endDate.difference(startDate).inDays; i++) {
      days.add( DateTime( startDate.year, startDate.month, startDate.day + i) );
    }
    return days;
  }

  // bool isHalfDay(TimeSlot timeSlot) {
  //   bool halfDay = false;
  //
  //   DateTime lunchtime = timeSlot.startTime.copyWith(hour: 12, minute: 0);
  //   if (timeSlot.startTime.isBefore(lunchtime) && (timeSlot.endTime.isBefore(lunchtime) || timeSlot.endTime.hour == lunchtime.hour)) {
  //     halfDay = true;
  //   }
  //   if ((timeSlot.startTime.hour == lunchtime.hour || timeSlot.startTime.isAfter(lunchtime)) && timeSlot.endTime.isAfter(lunchtime)) {
  //     halfDay = true;
  //   }
  //   return halfDay;
  // }

  // List<double> getDiscountPerDay(TimeSlot timeSlot) {
  //   List<DateTime> days = getDaysInBetween(timeSlot.startTime, timeSlot.endTime);
  //   List<double> discountPerDay = List.filled(days.length, 100.0);
  //
  //   /// middle days 80% discount
  //   days.asMap().forEach((idx, val) {
  //     if (idx > 0 && idx < days.length - 1) {
  //       discountPerDay[idx] = 80.0;
  //     }
  //   });
  //
  //   /// first half day 50% discount
  //   if (days.isNotEmpty) {
  //     if (isHalfDay(timeSlot)) {
  //       discountPerDay[0] = 50.0;
  //     }
  //   }
  //
  //   return discountPerDay;
  // }

  double getPositionTotal() {
    double total = 0.0;

    double mandatory = 0.0;
    for(Product position in getMandatoryPositionsWithCounterAndWithoutPackages()) {
      mandatory += position.price * position.counter;
    }

    double optional = 0.0;
    for(Product position in getOptionalPositionsWithCounter()) {
      optional += position.price * position.counter;
    }

    double packages = getPackageTotal();

    total = mandatory + optional + packages;

    return total;
  }

  void setReadCancellationPolicy(bool readCancellationPolicy) {
    this.readCancellationPolicy = readCancellationPolicy;
  }

  bool hasReadCancellationPolicy() {
    return readCancellationPolicy;
  }

  bool hasMarketType() {
    return marketType != MarketType.none;
  }

  bool hasOrgFormType() {
    return orgFormType > 0;
  }

  bool hasEventDescription() {
    return eventDescription.isNotEmpty;
  }

  void refreshOrder() {
    notifyListeners();
  }

  void setStartTime(DateTime dateTime) {
    if (dateTime.hour == 0 && dateTime.minute == 0) {
      timeSlot.startTime = dateTime.copyWith(hour: 8, minute: 0);
    } else {
      timeSlot.startTime = dateTime;
    }
    notifyListeners();
  }

  void setEndTime(DateTime dateTime) {
    if (dateTime.hour == 0 && dateTime.minute == 0) {
      timeSlot.endTime = dateTime.copyWith(hour: 18, minute: 0);
    } else {
      timeSlot.endTime = dateTime;
    }
    notifyListeners();
  }

  Future<Map<Package, EventKit>> getAvailableEventKits(Scenario scenario) async {
    List<DateTime> days = getDaysInBetween(timeSlot.startTime, timeSlot.endTime);

    List<EventKit> tmp = [];
    if (scenario.id > 0) {
      tmp = await EventKitService(scenario: scenario).fetchData();
    }

    Map<Package, EventKit> eventKits = {};
    for (EventKit eventKit in tmp) {
      if (eventKit.packages.isNotEmpty) {
        Package firstPackage = eventKit.packages.first;
        eventKits[firstPackage] = eventKit.copyWith(price: eventKit.price * days.length);
      }
    }

    return eventKits;
  }
}
