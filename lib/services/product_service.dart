import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../product.dart';
import '../scenario.dart';
import 'api_service_base.dart';

class ProductService extends ApiServiceBase {
  static const _cacheKeyBase = 'cached_products_';
  static const _etagKeyBase = 'cached_etag_products_';
  static const _lastUpdatedKeyBase = 'last_updated_products_';
  static const _cacheTTL = Duration(minutes: 30);

  final Scenario scenario;

  String get _cacheKey => '$_cacheKeyBase${scenario.id}';
  String get _etagKey => '$_etagKeyBase${scenario.id}';
  String get _lastUpdatedKey => '$_lastUpdatedKeyBase${scenario.id}';

  /// Default data if nothing in cache or network error
  final List<Product> defaultData = [
    // Product(id: 1, category: Category.Pflicht, packages: [], title: "Demo Bühne Klein", description: "(15x15m)", price: 120.00, counter: 4, min: 1, max: 10, assembly: 2, dismantling: 1),
    // Product(id: 2, category: Category.Pflicht, packages: [], title: "Demo Straßenabsperrung", description: "Mannheimer Gitter (2,5 m Breite (1,10 Höhe) x 28 = 70m)", price: 700.00, counter: 1, min: 1, max: 10, assembly: 2, dismantling: 1),
    // Product(id: 3, category: Category.Pflicht, packages: [], title: "Demo Tensatoren", description: "(Durchschnitt 15), 2m breit", price: 15.00, counter: 5, min: 1, max: 10, assembly: 2, dismantling: 1),
    // Product(id: 4, category: Category.Pflicht, packages: [], title: "Demo Reinigung Veranstaltungsfläche", description: "durch Veranstalter, oder i.A.", price: 15.00, counter: 1, min: 1, max: 10, assembly: 2, dismantling: 1),
    // Product(id: 5, category: Category.Zusatz, packages: [], title: "Demo Barhocker", description: "(0,4m x 0,4m x 0,8m)", price: 12.00, counter: 0, min: 0, max: 10, assembly: 2, dismantling: 1),
    // Product(id: 6, category: Category.Zusatz, packages: [], title: "Demo Stuhl", description: "(Standard-Klappstuhl)", price: 5.00, counter: 0, min: 0, max: 10, assembly: 2, dismantling: 1),
    // Product(id: 7, category: Category.Zusatz, packages: [], title: "Demo Biergarnitur Standard", description: "(1 Tisch, 2 Bänke: 2,0m x 0,6m (Bank: 0,3) x 0,7m)", price: 15.00, counter: 0, min: 0, max: 10, assembly: 2, dismantling: 1),
    // Product(id: 8, category: Category.Service, packages: [], title: "Demo Schuko", description: "", price: 500, counter: 0, min: 0, max: 10, assembly: 2, dismantling: 1),
    // Product(id: 9, category: Category.Service, packages: [], title: "Demo Starkstrom", description: "", price: 800, counter: 0, min: 0, max: 10, assembly: 2, dismantling: 1),
    // Product(id: 10, category: Category.Auswahl, packages: [Package.S], title: "AAA, 1", description: "aaa", price: 10, counter: 2, min: 2, max: 2, assembly: 2, dismantling: 1),
    // Product(id: 11, category: Category.Auswahl, packages: [Package.S,Package.M], title: "BBB, 1 oder 2", description: "bbb", price: 10, counter: 2, min: 2, max: 2, assembly: 2, dismantling: 1),
    // Product(id: 12, category: Category.Auswahl, packages: [Package.S,Package.M,Package.L], title: "CCC, 1, 2 oder 3", description: "ccc", price: 10, counter: 2, min: 0, max: 10, assembly: 2, dismantling: 1),
    // Product(id: 13, category: Category.Auswahl, packages: [Package.M], title: "DDD, 2", description: "ddd", price: 10, counter: 2, min: 2, max: 2, assembly: 2, dismantling: 1),
    // Product(id: 14, category: Category.Auswahl, packages: [Package.M], title: "EEE, 2", description: "eee", price: 10, counter: 2, min: 2, max: 2, assembly: 2, dismantling: 1),
    // Product(id: 15, category: Category.Auswahl, packages: [Package.M,Package.L], title: "FFF, 2 oder 3", description: "fff", price: 10, counter: 2, min: 2, max: 6, assembly: 2, dismantling: 1),
    // Product(id: 16, category: Category.Auswahl, packages: [Package.M,Package.L], title: "GGG, 2 oder 3", description: "ggg", price: 10, counter: 2, min: 2, max: 2, assembly: 2, dismantling: 1),
    // Product(id: 17, category: Category.Auswahl, packages: [Package.L], title: "HHH, 3", description: "hhh", price: 10, counter: 2, min: 2, max: 6, assembly: 2, dismantling: 1),
    // Product(id: 18, category: Category.Auswahl, packages: [Package.L], title: "III, 3", description: "iii", price: 10, counter: 2, min: 2, max: 2, assembly: 2, dismantling: 1),
  ];

  ProductService({
    required this.scenario
  });

  List<Product> parseData(String rawJson) {
    final list = jsonDecode(rawJson) as List;
    return list.map((e) => Product.fromJson(e)).toList();
  }

  /// Loads data from the cache (or fallback to default)
  Future<List<Product>> loadFromCache() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    if (cached != null) {
      return parseData(cached);
    }
    return [];
  }

  /// Updates data if cache is outdated (TTL) or missing
  Future<List<Product>> updateIfStale() async {
    final String url = "https://api2.fair-urban-space.de/api/v2/kits/scenarios/${scenario.id}/products";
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

  /// Optionally get all products directly (cache + update)
  Future<List<Product>> fetchData() async {
    final fromCache = await loadFromCache();
    final fresh = await updateIfStale();
    return fresh.isNotEmpty ? fresh : fromCache.isNotEmpty ? fromCache : defaultData;
  }
}
