import 'package:intl/intl.dart';

class Content {
  final String title;
  final String headline;
  final String body;
  final DateTime date;
  final String image;
  final String url;

  Content({required this.title, required this.headline, required this.body, required this.date, required this.image, required this.url});

  factory Content.fromJSON(Map<String, dynamic> json) {
    return Content(
      title: json['title'] ?? '',
      headline: json['headline'] ?? '',
      body: json['body'] ?? '',
      date: parseDateTime("${json['date'] ?? DateTime.now()}"),
      image: json['image'] ?? '',
      url: json['url'] ?? '',
    );
  }

  static DateTime parseDateTime(String dateString) {
    try {
      return DateFormat('yyyy-MM-dd').parse(dateString);
    } on Exception {
      return DateTime.now();
    }
  }
}
