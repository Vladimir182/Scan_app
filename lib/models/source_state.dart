import 'package:flutter/material.dart';

class SourceState extends ChangeNotifier {
  final List<String> _selectedPaths = [];

  List<String> get selectedPaths => List.unmodifiable(_selectedPaths);

  void addFiles(List<String> paths) {
    _selectedPaths.addAll(paths);
    notifyListeners();
  }

  void addFolder(String path) {
    _selectedPaths.add(path);
    notifyListeners();
  }

  void clear() {
    _selectedPaths.clear();
    notifyListeners();
  }
}
