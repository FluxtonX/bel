import 'package:flutter/material.dart';

class BaselineController extends ChangeNotifier {
  String? _baselineQuizType;

  String? get baselineQuizType => _baselineQuizType;

  void selectQuizType(String type) {
    _baselineQuizType = type;
    notifyListeners();
    // In a real app, logic to navigate or update Firestore would go here
  }
}
