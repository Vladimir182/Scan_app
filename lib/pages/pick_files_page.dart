import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/source_state.dart';

class PickFilesPage extends StatelessWidget {
  const PickFilesPage({super.key});

  Future<void> pickFiles(BuildContext context) async {
    final sourceState = context.read<SourceState>();
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null) {
      final files = kIsWeb
          ? result.files.map((f) => f.name).toList()
          : result.paths.whereType<String>().toList();

      if (files.isNotEmpty) {
        sourceState.addFiles(files);
        scaffoldMessenger.showSnackBar(
          SnackBar(
            duration: const Duration(milliseconds: 400),
            content: Text('Selected ${files.length} files'),
          ),
        );
      }
    }
  }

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
    final mediaQuery = MediaQuery.of(context);

    final width = mediaQuery.size.width;
    final isSmallScreen = width < 600; // phone
    final isTablet = width >= 600 && width < 800; // tablet
    final isDesktop = width >= 800; // desktop

    final iconSize = isSmallScreen ? 30.0 : (isTablet ? 36.0 : 40.0);
    final textSize = isSmallScreen ? 14.0 : (isTablet ? 15.0 : 16.0);
    final buttonPadding = isSmallScreen ? 12.0 : (isTablet ? 14.0 : 16.0);
    final spacing = isSmallScreen ? 10.0 : (isTablet ? 14.0 : 18.0);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('File & Folder Selection'),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(buttonPadding),
        child: Column(
          children: [
            // --- адаптивний розподіл карток ---
            if (isSmallScreen)
              Column(
                children: [
                  _buildCardButton(
                    context,
                    onTap: () => pickFiles(context),
                    color: Colors.teal[50],
                    icon: Icons.insert_drive_file,
                    iconSize: iconSize,
                    text: 'Pick Files',
                    textSize: textSize,
                  ),
                  SizedBox(height: spacing),
                  _buildCardButton(
                    context,
                    onTap: () => pickFolder(context),
                    color: Colors.blue[50],
                    icon: Icons.folder_open,
                    iconSize: iconSize,
                    text: 'Pick Folder (Windows)',
                    textSize: textSize,
                  ),
                ],
              )
            else if (isTablet)
              Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  SizedBox(
                    width: (width - spacing * 3) / 2,
                    child: _buildCardButton(
                      context,
                      onTap: () => pickFiles(context),
                      color: Colors.teal[50],
                      icon: Icons.insert_drive_file,
                      iconSize: iconSize,
                      text: 'Pick Files',
                      textSize: textSize,
                    ),
                  ),
                  SizedBox(
                    width: (width - spacing * 3) / 2,
                    child: _buildCardButton(
                      context,
                      onTap: () => pickFolder(context),
                      color: Colors.blue[50],
                      icon: Icons.folder_open,
                      iconSize: iconSize,
                      text: 'Pick Folder (Windows)',
                      textSize: textSize,
                    ),
                  ),
                ],
              )
            else // Desktop
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: _buildCardButton(
                      context,
                      onTap: () => pickFiles(context),
                      color: Colors.teal[50],
                      icon: Icons.insert_drive_file,
                      iconSize: iconSize,
                      text: 'Pick Files',
                      textSize: textSize,
                    ),
                  ),
                  SizedBox(width: spacing),
                  Expanded(
                    child: _buildCardButton(
                      context,
                      onTap: () => pickFolder(context),
                      color: Colors.blue[50],
                      icon: Icons.folder_open,
                      iconSize: iconSize,
                      text: 'Pick Folder (Windows)',
                      textSize: textSize,
                    ),
                  ),
                ],
              ),

            SizedBox(height: spacing * 1.5),

            // --- кількість вибраних файлів ---
            if (selectedPaths.isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Selected ${selectedPaths.length} files',
                    style: TextStyle(
                      fontSize: textSize,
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
                    title: Text(
                      selectedPaths[index],
                      style: TextStyle(fontSize: textSize),
                    ),
                  );
                },
              ),
            ),

            // --- button "Start Scanning" ---
            Container(
              margin: EdgeInsets.only(bottom: buttonPadding),
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal[50],
                  elevation: 3,
                  padding: EdgeInsets.symmetric(vertical: buttonPadding),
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
                child: Text(
                  'Start Scanning',
                  style: TextStyle(color: Colors.black, fontSize: textSize),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardButton(
    BuildContext context, {
    required VoidCallback onTap,
    required Color? color,
    required IconData icon,
    required double iconSize,
    required String text,
    required double textSize,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: color,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: EdgeInsets.all(iconSize / 1.4),
          child: Column(
            children: [
              Icon(icon, size: iconSize, color: Colors.teal),
              const SizedBox(height: 10),
              Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: textSize),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
