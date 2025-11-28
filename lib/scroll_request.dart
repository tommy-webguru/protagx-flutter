import 'package:flutter/material.dart';

class ScrollRequest {
  final GlobalKey key;
  // To ensure that the listener retriggers even with the same key
  final DateTime timestamp;

  ScrollRequest({required this.key, required this.timestamp});

  // Optional: Override == and hashCode if you want to compare ScrollRequest objects directly,
  // but this is not necessary for the pure trigger mechanism with timestamp.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ScrollRequest &&
              runtimeType == other.runtimeType &&
              key == other.key &&
              timestamp == other.timestamp;

  @override
  int get hashCode => key.hashCode ^ timestamp.hashCode;
}