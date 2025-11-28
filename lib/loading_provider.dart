import 'package:flutter/material.dart';

class LoadingProvider with ChangeNotifier {
  bool _loading = false;
  bool get loading => _loading;

  void setLoad(bool status) {
    _loading = status;
    notifyListeners();
  }
}