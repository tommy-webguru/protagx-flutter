class CalendarDate {
  final DateTime date;
  final String bookingAm;
  final String bookingPm;
  final bool available;
  final String type;

  CalendarDate({
    required this.date,
    this.bookingAm = '',
    this.bookingPm = '',
    this.available = true,
    this.type = '',
  });

  /// Factory constructor to create from JSON
  factory CalendarDate.fromJson(Map<String, dynamic> json) {
    return CalendarDate(
      date: DateTime.parse(json['date']),
      bookingAm: (json['booking_am'] ?? '') as String,
      bookingPm: (json['booking_pm'] ?? '') as String,
      available: json['available'] ?? false,
      type: (json['type']?? '') as String,
    );
  }

  CalendarDate copyWith({
    DateTime? date,
    String? bookingAm,
    String? bookingPm,
    bool? available,
    String? type
  }) {
    return CalendarDate(
        date: date ?? this.date,
        bookingAm: bookingAm ?? this.bookingAm,
        bookingPm: bookingPm ?? this.bookingPm,
        available: available ?? this.available,
        type: type ?? this.type
    );
  }

  /// Returns the data as a JSON map
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String().split('T').first, // "YYYY-MM-DD"
      'booking_am': bookingAm,
      'booking_pm': bookingPm,
      'available': available,
      'type': type,
    };
  }

  @override
  String toString() {
    return toJson().toString();
  }
}