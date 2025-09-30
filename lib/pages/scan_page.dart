import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/scan_state.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScanState>().resetProgress();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scanState = context.watch<ScanState>();
    final selectedPaths =
        ModalRoute.of(context)!.settings.arguments as List<String>;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Scanning"),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Scan button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal[50],
                elevation: 3,
              ),
              onPressed: scanState.isScanning
                  ? (scanState.isPaused
                        ? () => context.read<ScanState>().resume()
                        : () => context.read<ScanState>().pause())
                  : () {
                      context.read<ScanState>().resetProgress();
                      context.read<ScanState>().startScan(
                        selectedPaths,
                        context,
                      );
                    },
              child: Text(
                scanState.isScanning
                    ? (scanState.isPaused ? 'Resume' : 'Pause')
                    : 'Start Scan',
                style: const TextStyle(color: Colors.black),
              ),
            ),
            const SizedBox(height: 20),

            // Progress bar
            LinearProgressIndicator(
              value: scanState.progress,
              minHeight: 10,
              borderRadius: BorderRadius.circular(8),
              color: Colors.teal,
              backgroundColor: Colors.blue[50],
            ),
            const SizedBox(height: 10),

            // Progress percentage
            Text(
              '${(scanState.progress * 100).toStringAsFixed(0)}%',
              style: const TextStyle(fontSize: 18),
            ),

            // Last scanned files
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Recent files:",
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 10),

            // List of selected files
            Expanded(
              child: ListView.builder(
                itemCount: selectedPaths.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: const Icon(Icons.insert_drive_file),
                    title: Text(selectedPaths[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
