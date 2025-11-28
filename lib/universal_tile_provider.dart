import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Common interface for providing a TileProvider depending on the platform.
class UniversalTileProvider {
  static Future<TileProvider> create(String cacheBoxName) async {
    if (kIsWeb) {
      await Hive.initFlutter();
      final box = await Hive.openBox<Uint8List>(cacheBoxName);
      return _WebCachedTileProvider(box);
    } else {
      final dir = await getApplicationDocumentsDirectory();
      return _NativeCachedTileProvider(dir);
    }
  }
}

class _WebCachedTileProvider extends TileProvider {
  final Box<Uint8List> cacheBox;
  final http.Client httpClient = http.Client();

  _WebCachedTileProvider(this.cacheBox);

  @override
  ImageProvider getImage(TileCoordinates coords, TileLayer layer) {
    final key = '${coords.z}/${coords.x}/${coords.y}';
    final cachedBytes = cacheBox.get(key);

    final url = layer.urlTemplate!
        .replaceAll('{z}', coords.z.toString())
        .replaceAll('{x}', coords.x.toString())
        .replaceAll('{y}', coords.y.toString());

    if (cachedBytes != null) {
      return MemoryImage(cachedBytes);
    }

    return _NetworkImageWithCacheWeb(
      url,
      key,
      cacheBox,
      httpClient,
    );
  }
}

class _NativeCachedTileProvider extends TileProvider {
  final Directory directory;

  _NativeCachedTileProvider(this.directory);

  @override
  ImageProvider getImage(TileCoordinates coords, TileLayer layer) {
    final key = '${coords.z}/${coords.x}/${coords.y}';
    final path = '${directory.path}/tile_cache/$key.png';
    final file = File(path);

    final url = layer.urlTemplate!
        .replaceAll('{z}', coords.z.toString())
        .replaceAll('{x}', coords.x.toString())
        .replaceAll('{y}', coords.y.toString());

    return _NetworkImageWithFileCache(url, file);
  }
}

/// Web-Version
class _NetworkImageWithCacheWeb extends ImageProvider<_NetworkImageWithCacheWeb> {
  final String url;
  final String cacheKey;
  final Box<Uint8List> cacheBox;
  final http.Client client;

  _NetworkImageWithCacheWeb(this.url, this.cacheKey, this.cacheBox, this.client);

  @override
  Future<_NetworkImageWithCacheWeb> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<_NetworkImageWithCacheWeb>(this);
  }

  @override
  ImageStreamCompleter loadImage(
      _NetworkImageWithCacheWeb key,
      ImageDecoderCallback decode,
      ) {
    return OneFrameImageStreamCompleter(_loadAsync(decode));
  }

  Future<ImageInfo> _loadAsync(ImageDecoderCallback decode) async {
    final response = await client.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw Exception('HTTP failed: ${response.statusCode}');
    }

    final bytes = response.bodyBytes;
    await cacheBox.put(cacheKey, bytes);

    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final codec = await decode(buffer);
    final frame = await codec.getNextFrame();
    return ImageInfo(image: frame.image);
  }

  @override
  bool operator ==(Object other) =>
      other is _NetworkImageWithCacheWeb && url == other.url;

  @override
  int get hashCode => url.hashCode;
}

/// Native-Version
class _NetworkImageWithFileCache extends ImageProvider<_NetworkImageWithFileCache> {
  final String url;
  final File file;

  _NetworkImageWithFileCache(this.url, this.file);

  @override
  Future<_NetworkImageWithFileCache> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<_NetworkImageWithFileCache>(this);
  }

  @override
  ImageStreamCompleter loadImage(
      _NetworkImageWithFileCache key,
      ImageDecoderCallback decode,
      ) {
    return OneFrameImageStreamCompleter(_loadAsync(decode));
  }

  Future<ImageInfo> _loadAsync(ImageDecoderCallback decode) async {
    Uint8List bytes;

    if (await file.exists()) {
      bytes = await file.readAsBytes();
    } else {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) {
        throw Exception('Tile download failed: ${response.statusCode}');
      }
      bytes = response.bodyBytes;
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes);
    }

    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final codec = await decode(buffer);
    final frame = await codec.getNextFrame();
    return ImageInfo(image: frame.image);
  }

  @override
  bool operator ==(Object other) =>
      other is _NetworkImageWithFileCache && url == other.url;

  @override
  int get hashCode => url.hashCode;
}