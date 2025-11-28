import 'event_size.dart';
import 'event_type.dart';

class Scenario {
  final int id;
  final String name;
  final String description;
  final EventType eventType;
  final EventSize eventSize;

  Scenario({required this.id, required this.name, required this.description, required this.eventSize, required this.eventType });

  factory Scenario.fromJson(Map<String, dynamic> json) {
    try {
      return Scenario(
          id: int.parse("${json['id']}"),
          name: json['name'],
          description: json['description'],
          eventType: json['event_type'] != null
              ? EventType.values.byName(json['event_type'])
              : EventType.none,
          eventSize: json['event_size'] != null
              ? EventSize.values.byName(json['event_size'])
              : EventSize.none
      );
    } catch (e) {
      print("############ $e");
      print(json);
    }

    return Scenario(id: 0, name: "scenario demo", description: "scenario demo description", eventSize: EventSize.none, eventType: EventType.none);
  }

  String getTitle() {
    return name;
  }

  String getDescription() {
    return description;
  }
}