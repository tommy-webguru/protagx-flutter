import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../location.dart';
import 'api_service_base.dart';

class LocationService extends ApiServiceBase {
  static const _cacheKey = 'cached_locations';
  static const _etagKey = 'cached_etag_locations';
  static const _lastUpdatedKey = 'last_updated_locations';
  static const _cacheTTL = Duration(minutes: 30);

  /// Default data if nothing in cache or network error
  final List<Location> defaultData = [
    // Location(
    //   id: 1,
    //   name: "Hardenbergplatz",
    //   latitude: 52.50691835,
    //   longitude: 13.33276798,
    //   description: "Der Platz befindet sich unmittelbar vor dem Bahnhof Zoologischer Garten, einem bedeutenden Verkehrsknotenpunkt der Stadt. Diese Nähe gewährleistet eine hervorragende Anbindung an den öffentlichen Nahverkehr, einschließlich S-Bahn, U-Bahn und zahlreicher Buslinien. Zudem grenzen wichtige Straßen wie die Hardenbergstraße und die Joachimsthaler Straße an den Platz, was auch die Erreichbarkeit für den Individualverkehr erleichtert.",
    // ),
    // Location(
    //     id: 2,
    //     name: "Steinplatz",
    //     latitude: 52.50874349,
    //     longitude: 13.32539897,
    //     description: "Der Steinplatz ist ein Platz im Berliner Ortsteil Charlottenburg des Bezirks Charlottenburg-Wilmersdorf. Er liegt etwa mittig an der Hardenbergstraße gegenüber der Universität der Künste (UdK) und wurde nach dem Staatsmann und Reformer Freiherr Heinrich Friedrich Karl vom und zum Stein benannt, einem Zeitgenossen Hardenbergs. Der Steinplatz in Berlin ist sehr gut an öffentliche Verkehrsmittel angebunden. Die Buslinien 245 und M45 halten direkt am Steinplatz."
    //
    // ),
    // Location(
    //     id: 3,
    //     name: "Ernst-Reuter-Platz",
    //     latitude: 52.51270675,
    //     longitude: 13.32194371,
    //     description: "Der Ernst-Reuter-Platz in Berlin ist ein bedeutender öffentlicher Platz, der sich durch seine einzigartige Architektur und seine zentrale Lage auszeichnet. Er ist gut mit öffentlichen Verkehrsmitteln erreichbar. Die U-Bahn-Station 'Ernst-Reuter-Platz' der Linien U2 und U12 befindet sich direkt unter dem Platz. Zusätzlich gibt es Buslinien, wie beispielsweise die Linien 245, M45 und N2."
    // ),
  ];

  LocationService();

  List<Location> parseLocations(String rawJson) {
    final list = jsonDecode(rawJson) as List;
    return list.map((e) => Location.fromJson(e)).toList();
  }

  /// Loads data from the cache (or fallback to default)
  Future<List<Location>> loadFromCache() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    if (cached != null) {
      return parseLocations(cached);
    }
    return [];
  }

  /// Updates data if cache is outdated (TTL) or missing
  Future<List<Location>> updateIfStale() async {
    final String url = 'https://api2.fair-urban-space.de/api/v2/kits/locations';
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

        return parseLocations(body);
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

  /// Optionally get all locations directly (cache + update)
  Future<List<Location>> fetchData() async {
    final fromCache = await loadFromCache();
    final fresh = await updateIfStale();
    return fresh.isNotEmpty ? fresh : fromCache.isNotEmpty ? fromCache : defaultData;
  }
}
