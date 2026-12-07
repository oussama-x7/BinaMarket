import 'package:flutter/material.dart';

class TrackProjectLogic extends ChangeNotifier {
  int _selectedSegment = 0; // 0 = Budget, 1 = Roadmap, 2 = Tracking

  int get selectedSegment => _selectedSegment;

  void selectSegment(int index) {
    if (_selectedSegment == index) return;
    _selectedSegment = index;
    notifyListeners();
  }

  String formatMillions(int amountDa) {
    final m = amountDa / 1000000;
    return '${m.toStringAsFixed(2)} M';
  }

  String formatDa(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
