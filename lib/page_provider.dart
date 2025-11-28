import 'package:flutter/material.dart';

class PageProvider with ChangeNotifier {
  String _page = "";

  String get page => _page;

  void setPage(String page) {
    _page = page;
    notifyListeners();
  }
}