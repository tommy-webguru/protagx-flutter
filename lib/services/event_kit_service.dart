import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../event_kit.dart';
import '../scenario.dart';
import 'api_service_base.dart';

class EventKitService extends ApiServiceBase {
  static const _cacheKeyBase = 'cached_event_kit_';
  static const _etagKeyBase = 'cached_etag_event_kit_';
  static const _lastUpdatedKeyBase = 'last_updated_event_kit_';
  static const _cacheTTL = Duration(minutes: 30);

  final Scenario scenario;

  String get _cacheKey => '$_cacheKeyBase${scenario.id}';
  String get _etagKey => '$_etagKeyBase${scenario.id}';
  String get _lastUpdatedKey => '$_lastUpdatedKeyBase${scenario.id}';

  /// Default data if nothing in cache or network error
  final List<EventKit> defaultData = [
  ];

  EventKitService({
    required this.scenario
  });

  List<EventKit> parseData(String rawJson) {
    final list = jsonDecode(rawJson) as List;
    return list.map((e) => EventKit.fromJson(e)).toList();
  }

  /// Loads data from the cache (or fallback to default)
  Future<List<EventKit>> loadFromCache() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    if (cached != null) {
      return parseData(cached);
    }
    return [];
  }

  /// Updates data if cache is outdated (TTL) or missing
  Future<List<EventKit>> updateIfStale() async {
    final String url = "https://api2.fair-urban-space.de/api/v2/kits/scenarios/${scenario.id}/kits";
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
      debugPrint("updateIfStale error: $e");
    }

    return []; // Fallback: empty list
  }

  /// Optionally get all products directly (cache + update)
  Future<List<EventKit>> fetchData() async {
    final fromCache = await loadFromCache();
    final fresh = await updateIfStale();
    return fresh.isNotEmpty ? fresh : fromCache.isNotEmpty ? fromCache : defaultData;
  }
}
