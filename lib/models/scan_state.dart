import 'dart:async';
import 'package:flutter/material.dart';
import '../models/log_state.dart';

class ScanState extends ChangeNotifier {
  final LogState logState; // logging service

  ScanState(this.logState);

  double _progress = 0;
  bool _isScanning = false;
  bool _isPaused = false;

  List<String> logs = []; // all log entries are stored here

  double get progress => _progress;
  bool get isScanning => _isScanning;
  bool get isPaused => _isPaused;

  // Start scanning files
  Future<void> startScan(List<String> sources, BuildContext context) async {
    _isScanning = true;
    _progress = 0;
    _isPaused = false;
    logs.add("Scan started: ${DateTime.now()}");
    notifyListeners();

    final total = sources.length;
    for (int i = 0; i < total; i++) {
      while (_isPaused) {
        await Future.delayed(const Duration(milliseconds: 300));
      }
      await Future.delayed(const Duration(seconds: 1));
      _progress = (i + 1) / total;
      logs.add("File scanned: ${sources[i]}");
      notifyListeners();
    }

    _isScanning = false;
    logs.add("Scan completed: ${DateTime.now()}");
    notifyListeners();

    // Navigate to results after scan completes
    // ignore: use_build_context_synchronously
    Navigator.pushReplacementNamed(context, '/results', arguments: sources);
  }

  // Pause scanning
  void pause() {
    if (_isScanning) {
      _isPaused = true;
      logState.addLog("Scan paused");
      notifyListeners();
    }
  }

  // Resume scanning
  void resume() {
    if (_isScanning && _isPaused) {
      _isPaused = false;
      logState.addLog("Scan resumed");
      notifyListeners();
    }
  }

  // Reset scan state
  void reset() {
    _progress = 0;
    _isScanning = false;
    _isPaused = false;
    logState.addLog("Scan state reset");
    notifyListeners();
  }

  // Reset LinearProgressIndicator
  void resetProgress() {
    _progress = 0;
    _isScanning = false;
    _isPaused = false;
    notifyListeners();
  }

  // Clear logs
  void clearLogs() {
    logs.clear();
    notifyListeners();
  }
}
