class Coordinates {
  final double latitude;
  final double longitude;

  Coordinates({ required this.latitude, required this.longitude});

  factory Coordinates.fromJSON(Map<String, dynamic> json) {
    return Coordinates(
      latitude: double.parse("${json['latitude']}"),
      longitude: double.parse("${json['longitude']}"),
    );
  }
}
