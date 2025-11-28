import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../location.dart';
import '../scenario.dart';
import 'api_service_base.dart';

class ScenarioService extends ApiServiceBase {
  static const _cacheKeyBase = 'cached_scenarios_';
  static const _etagKeyBase = 'cached_etag_scenarios_';
  static const _lastUpdatedKeyBase = 'last_updated_scenarios_';
  static const _cacheTTL = Duration(minutes: 30);

  final Location location;

  String get _cacheKey => '$_cacheKeyBase${location.id}';
  String get _etagKey => '$_etagKeyBase${location.id}';
  String get _lastUpdatedKey => '$_lastUpdatedKeyBase${location.id}';

  /// Default data if nothing in cache or network error
  final List<Scenario> defaultData = [
    // Scenario(
    //   id: 7,
    //   eventType: EventType.culture,
    //   name: "Demo Kulturveranstaltung Klein",
    //   description: "Demo Kulturveranstaltung Klein",
    //   eventSize: EventSize.small,
    // ),
    // Scenario(
    //   id: 8,
    //   eventType: EventType.culture,
    //   name: "Demo Kulturveranstaltung Mittel",
    //   description: "Demo Kulturveranstaltung Mittel",
    //   eventSize: EventSize.medium,
    // ),
    // Scenario(
    //   id: 9,
    //   eventType: EventType.culture,
    //   name: "Demo Kulturveranstaltung Groß",
    //   description: "Demo Kulturveranstaltung Groß",
    //   eventSize: EventSize.large,
    // ),
    // Scenario(
    //   id: 5,
    //   eventType: EventType.info,
    //   name: "Demo Infoveranstaltung Klein",
    //   description: "Demo Infoveranstaltung Klein",
    //   eventSize: EventSize.small,
    // ),
    // Scenario(
    //   id: 4,
    //   eventType: EventType.info,
    //   name: "Demo Infoveranstaltung Mittel",
    //   description: "Demo Infoveranstaltung Mittel",
    //   eventSize: EventSize.medium,
    // ),
    // Scenario(
    //   id: 6,
    //   eventType: EventType.info,
    //   name: "Demo Infoveranstaltung Groß",
    //   description: "Demo Infoveranstaltung Groß",
    //   eventSize: EventSize.large,
    // ),
    // Scenario(
    //   id: 1,
    //   eventType: EventType.market,
    //   name: "Demo Markt Klein",
    //   description: "Demo Markt Klein",
    //   eventSize: EventSize.small,
    // ),
    // Scenario(
    //   id: 10,
    //   eventType: EventType.market,
    //   name: "Demo Markt Mittel",
    //   description: "Demo Markt Mittel",
    //   eventSize: EventSize.medium,
    // ),
    // Scenario(
    //   id: 3,
    //   eventType: EventType.market,
    //   name: "Demo Markt Groß",
    //   description: "Demo Markt Groß",
    //   eventSize: EventSize.large,
    // ),
  ];

  ScenarioService({
    required this.location
  });

  List<Scenario> parseData(String rawJson) {
    final list = jsonDecode(rawJson) as List;
    return list.map((e) => Scenario.fromJson(e)).toList();
  }

  /// Loads data from the cache (or fallback to default)
  Future<List<Scenario>> loadFromCache() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    if (cached != null) {
      return parseData(cached);
    }
    return [];
  }

  /// Updates data if cache is outdated (TTL) or missing
  Future<List<Scenario>> updateIfStale() async {
    final String url = "https://api2.fair-urban-space.de/api/v2/kits/locations/${location.id}/scenarios";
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

  /// Optionally get all scenarios directly (cache + update)
  Future<List<Scenario>> fetchData() async {
    final fromCache = await loadFromCache();
    final fresh = await updateIfStale();
    return fresh.isNotEmpty ? fresh : fromCache.isNotEmpty ? fromCache : defaultData;
  }
}
