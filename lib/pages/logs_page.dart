import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test_app/models/log_state.dart';
import '../models/scan_state.dart';

class LogsPage extends StatelessWidget {
  const LogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Get logs from ScanState
    final logs = context.watch<ScanState>().logs;
    final clearLog = context.read<ScanState>().clearLogs;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Logs'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: clearLog,
            tooltip: 'Clear Table',
          ),
        ],
        centerTitle: true,
      ),
      body: logs.isEmpty
          ? const Center(
              child: Text(
                'No logs to display',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: logs.length,
              itemBuilder: (context, index) {
                return Card(
                  color: Colors.teal[50],
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.article_outlined),
                    title: Text(
                      logs[index],
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
