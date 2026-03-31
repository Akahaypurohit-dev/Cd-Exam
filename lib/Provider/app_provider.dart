import 'package:flutter/material.dart';

class AppProvider extends ChangeNotifier {
  bool _isOnboarded = false;
  int _streak = 7;
  double _readyScore = 78.0;

  bool get isOnboarded => _isOnboarded;
  int get streak => _streak;
  double get readyScore => _readyScore;

  void completeOnboarding() {
    _isOnboarded = true;
    notifyListeners();
  }

  void updateStreak(int newStreak) {
    _streak = newStreak;
    notifyListeners();
  }

  void updateReadyScore(double score) {
    _readyScore = score;
    notifyListeners();
  }
}

