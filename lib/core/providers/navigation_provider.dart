import 'package:flutter/material.dart';

class NavigationProvider with ChangeNotifier {
  bool _isNavBarVisible = true;
  bool get isNavBarVisible => _isNavBarVisible;

  void setNavBarVisibility(bool visible) {
    _isNavBarVisible = visible;
    notifyListeners();
  }
}