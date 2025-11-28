import 'dart:convert';

import 'package:flutter/services.dart';

class MimeTypeService {
  Map<String, String> defaultExtensionMap = {};

  static final MimeTypeService _singleton = MimeTypeService._internal();

  factory MimeTypeService() {
    return _singleton;
  }

  MimeTypeService._internal();

  /// Returns the extension for the given MIME type.
  ///
  /// If there are multiple extensions for [mime], return the first occurrence in
  /// the map. If there are no extensions for [mime], return [mime].
  ///
  /// 'm4a': 'audio/mp4' => Source: https://www.rfc-editor.org/rfc/rfc4337#page-3
  /// 'jpe': 'image/jpeg' => removed
  /// 'jpeg': 'image/jpeg' => removed
  ///
  Future<String> getMimeFromExtension(String ext) async {
    String mime = "";

    if (defaultExtensionMap.isEmpty) {
      try {
        final String response = await rootBundle.loadString('assets/data/extension.json');
        defaultExtensionMap = Map.from(await json.decode(response));
      } catch (e) {
        print("###### $e");
      }
    }

    var key = ext.toLowerCase();

    if (defaultExtensionMap.containsKey(key)) {
      mime = defaultExtensionMap[key]!;
    }

    return mime;
  }
}