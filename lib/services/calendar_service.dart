import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../calendar_date.dart';
import 'api_service_base.dart';

class CalendarService extends ApiServiceBase {
  static const _cacheKeyBase = 'cached_calendar_';
  static const _etagKeyBase = 'cached_etag_calendar_';
  static const _lastUpdatedKeyBase = 'last_updated_calendar_';
  static const _cacheTTL = Duration(minutes: 30);

  final DateTime dateTime;

  String get _cacheKey => '$_cacheKeyBase${dateTime.year}${dateTime.month}';
  String get _etagKey => '$_etagKeyBase${dateTime.year}${dateTime.month}';
  String get _lastUpdatedKey => '$_lastUpdatedKeyBase${dateTime.year}${dateTime.month}';

  /// Default data if nothing in cache or network error
  final List<CalendarDate> defaultData = [
    // CalendarDate.fromJson({
    //   "date": "2025-08-05",
    //   "booking_am": "TEST Lorem ipsum dolor sit amet, consectetuer adipiscing elit. Aenean commo",
    //   "booking_pm": "",
    //   "available": true,
    //   "type": "start"
    // }),
    // CalendarDate.fromJson({
    //   "date": "2025-08-06",
    //   "booking_am": "",
    //   "booking_pm": "TEST Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusan",
    //   "available": true,
    //   "type": ""
    // }),
    // CalendarDate.fromJson({
    //   "date": "2025-08-07",
    //   "booking_am": "TEST Far far away, behind the word mountains, far from the countries Vokali",
    //   "booking_pm": "TEST One morning, when Gregor Samsa woke from troubled dreams, he found him",
    //   "available": true,
    //   "type": "end"
    // })
  ];

  CalendarService({
    required this.dateTime
  });

  List<CalendarDate> parseData(String rawJson) {
    final list = jsonDecode(rawJson) as List;
    return list.map((e) => CalendarDate.fromJson(e)).toList();
  }

  /// Loads data from the cache (or fallback to default)
  Future<List<CalendarDate>> loadFromCache() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    if (cached != null) {
      return parseData(cached);
    }
    return [];
  }

  /// Updates data if cache is outdated (TTL) or missing
  Future<List<CalendarDate>> updateIfStale() async {
    final String url = "https://api2.fair-urban-space.de/api/v2/calendar/${dateTime.year}/${dateTime.month}";
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final lastUpdatedStr = prefs.getString(_lastUpdatedKey);
    final lastUpdated =
    lastUpdatedStr != null ? DateTime.tryParse(lastUpdatedStr) : null;

    if (lastUpdated != null && now.difference(lastUpdated) < _cacheTTL) {
      return await loadFromCache();
    }

    final headers = Map<String, String>.from(defaultHeaders);
    final cachedEtag = prefs.getString(_etagKey);
    if (cachedEtag != null) {
      headers['If-None-Match'] = cachedEtag;
    }

    try {
      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final body = utf8.decode(response.bodyBytes);

        // Save in cache
        await prefs.setString(_cacheKey, body);
        await prefs.setString(_lastUpdatedKey, now.toIso8601String());
        if (response.headers['etag'] != null) {
          await prefs.setString(_etagKey, response.headers['etag']!);
        }

        return parseData(body);
      } else if (response.statusCode == 304) {
        // No new result, but update timestamp
        await prefs.setString(_lastUpdatedKey, now.toIso8601String());
        return await loadFromCache();
      }
    } catch (e) {
      // Error handling possible
      print("updateIfStale error: $e");
    }

    return []; // Fallback: empty list
  }

  /// Optionally get all calendar entries directly (cache + update)
  Future<List<CalendarDate>> fetchData() async {
    final fromCache = await loadFromCache();
    final fresh = await updateIfStale();
    return fresh.isNotEmpty ? fresh : fromCache.isNotEmpty ? fromCache : defaultData;
  }
}
