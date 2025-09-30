import 'package:flutter/material.dart';

class LogEntry {
  final DateTime timestamp;
  final String message;
  LogEntry(this.message) : timestamp = DateTime.now();
}

class LogState extends ChangeNotifier {
  final List<LogEntry> _logs = [];

  List<LogEntry> get logs => List.unmodifiable(_logs);

  void addLog(String message) {
    _logs.add(LogEntry(message));
    notifyListeners();
  }

  void clearLogs() {
    _logs.clear();
    notifyListeners();
  }
}
