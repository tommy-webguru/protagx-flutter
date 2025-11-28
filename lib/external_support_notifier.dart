import 'package:flutter/material.dart';

import 'scroll_request.dart';

class ExternalSupportNotifier extends ChangeNotifier {
  ScrollRequest? _scrollToKeyRequest; // Zustand für die Scroll-Anfrage

  ScrollRequest? get scrollToKeyRequest => _scrollToKeyRequest;

  // Methode, um das Scrollen zu einem Key anzufordern
  void requestScrollToKey(GlobalKey key) {
    print("######### requestScrollToKey");
    _scrollToKeyRequest = ScrollRequest(key: key, timestamp: DateTime.now());
    notifyListeners();
  }

  // Methode, um die Anfrage zurückzusetzen, nachdem sie bearbeitet wurde
  void clearScrollToKeyRequest() {
    print("######### clearScrollToKeyRequest");
    if (_scrollToKeyRequest != null) {
      _scrollToKeyRequest = null;
      // Optional: notifyListeners() hier, wenn andere Teile darauf reagieren sollen,
      // dass die Anfrage gelöscht wurde. Oft nicht nötig für diesen Fall.
    }
  }
}