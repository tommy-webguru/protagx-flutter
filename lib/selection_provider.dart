import 'package:flutter/material.dart';

class SelectionProvider with ChangeNotifier {
  Map<String, bool> _selections;

  SelectionProvider(this._selections);

  bool isSelected(String key) {
    if (_selections.containsKey(key)) {
      return _selections[key]!;
    }
    return false;
  }

  void setSelection(String key, bool active) {
    _selections[key] = active;
    notifyListeners();
  }

  void updateSelections(Map<String, bool> newSelections) {
    _selections = Map<String, bool>.from(newSelections);
    notifyListeners();
  }
}