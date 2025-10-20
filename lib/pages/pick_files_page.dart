import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/source_state.dart';

class PickFilesPage extends StatelessWidget {
  const PickFilesPage({super.key});

  /// Pick files (all platforms)
  Future<void> pickFiles(BuildContext context) async {
    final sourceState = context.read<SourceState>();
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null) {
      // On web you cannot get real filesystem paths; use file names or bytes.
      final files = kIsWeb
          ? result.files.map((f) => f.name).toList()
          : result.paths.whereType<String>().toList();

      if (files.isNotEmpty) {
        sourceState.addFiles(files);
        scaffoldMessenger.showSnackBar(
          SnackBar(
            duration: Duration(milliseconds: 400),
            content: Text('Selected ${files.length} files'),
          ),
        );
      }
    }
  }

  /// Pick folder (Windows only)
  Future<void> pickFolder(BuildContext context) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    if (kIsWeb || Platform.isAndroid) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 1),
          content: Text(
            'Folder selection is available only on Windows. For Android/Web, please select files.',
          ),
        ),
      );
      return;
    }

    final sourceState = context.read<SourceState>();
    final folderPath = await FilePicker.platform.getDirectoryPath();
    if (folderPath == null) return;

    final dir = Directory(folderPath);
    if (!await dir.exists()) return;

    final List<String> files = [];
    await for (var entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) files.add(entity.path);
    }

    if (files.isNotEmpty) {
      sourceState.addFiles(files);
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Found ${files.length} files')),
      );
    } else {
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('No files found in the folder')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedPaths = context.watch<SourceState>().selectedPaths;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('File & Folder Selection'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Cards for picking files or folders
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => pickFiles(context),
                    child: Card(
                      color: Colors.teal[50],
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: const [
                            Icon(
                              Icons.insert_drive_file,
                              size: 40,
                              color: Colors.teal,
                            ),
                            SizedBox(height: 10),
                            Text('Pick Files', textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () => pickFolder(context),
                    child: Card(
                      color: Colors.blue[50],
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: const [
                            Icon(
                              Icons.folder_open,
                              size: 40,
                              color: Colors.blue,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Pick Folder (Windows)',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Show number of selected files and clear button
              ],
            ),
            const SizedBox(height: 20),
            if (selectedPaths.isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Selected ${selectedPaths.length} files',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.black),
                    tooltip: 'Clear all files',
                    onPressed: () => context.read<SourceState>().clear(),
                  ),
                ],
              ),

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

            // Start scanning button
            Container(
              margin: EdgeInsets.only(bottom: 20),
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal[50],
                  elevation: 3,
                ),
                onPressed: selectedPaths.isEmpty
                    ? null
                    : () {
                        Navigator.pushNamed(
                          context,
                          '/scan',
                          arguments: selectedPaths,
                        );
                      },
                child: const Text(
                  'Start Scanning',
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
