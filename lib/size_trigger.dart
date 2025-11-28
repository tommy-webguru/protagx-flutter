import 'package:flutter/material.dart';

class SizeTrigger extends ChangeNotifier {
  void trigger() {
    notifyListeners();
  }
}