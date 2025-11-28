import 'coordinates.dart';

class Location {
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final String description;

  Location({required this.id, required this.name, required this.latitude, required this.longitude, required this.description});

  factory Location.fromJson(Map<String, dynamic> json) {
    Coordinates coordinates = Coordinates.fromJSON(json['coordinates']);

    return Location(
      id: int.parse("${json['id']}"),
      name: json['name'],
      latitude: coordinates.latitude,
      longitude: coordinates.longitude,
      description: json['description'] ?? "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.",
    );
  }

  Location copyWith({
    int? id,
    String? name,
    double? latitude,
    double? longitude,
    String? description
  }) {
    return Location(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      description: description ?? this.description
    );
  }

  factory Location.from(Location objectA){
    return Location(
      id: objectA.id,
      name: objectA.name,
      latitude: objectA.latitude,
      longitude: objectA.longitude,
      description: objectA.description,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
    'description': description,
  };
}