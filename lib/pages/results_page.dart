import 'package:flutter/material.dart';
import '../models/scaned_file.dart';

class ResultPage extends StatefulWidget {
  const ResultPage({super.key});

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  List<ScannedFile> files = [];
  List<ScannedFile> filteredFiles = [];
  TextEditingController searchController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    // Load scanned files after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final paths = ModalRoute.of(context)!.settings.arguments as List<String>;
      List<ScannedFile> scanned = [];
      Map<String, int> hashCount = {}; // To count hashes

      for (var path in paths) {
        try {
          final file = await ScannedFile.fromPath(path);
          scanned.add(file);
          hashCount[file.hash] = (hashCount[file.hash] ?? 0) + 1;
        } catch (e) {
          // Skip file on error
        }
      }

      // Mark duplicates
      for (var file in scanned) {
        if (hashCount[file.hash]! > 1) {
          file.isDuplicate = true;
        }
      }

      setState(() {
        files = scanned;
        filteredFiles = List.from(scanned);
        isLoading = false;
      });
    });

    // Filter files when search query changes
    searchController.addListener(() {
      final query = searchController.text.toLowerCase();
      setState(() {
        filteredFiles = files
            .where((f) => f.name.toLowerCase().contains(query))
            .toList();
      });
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Clear the table
  void clearFiles() {
    setState(() {
      files.clear();
      filteredFiles.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Scan Results"),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt),
            onPressed: () {
              Navigator.pushNamed(context, '/logs');
            },
            tooltip: 'View Logs',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: clearFiles,
            tooltip: 'Clear Table',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Search field
                  TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      labelText: 'Search files',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.blue[50],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Name / Path')),
                          DataColumn(label: Text('Type')),
                          DataColumn(label: Text('Size (bytes)')),
                          DataColumn(label: Text('Modified Date')),
                          DataColumn(label: Text('SHA-256 Hash')),
                          DataColumn(label: Text('Duplicate')),
                        ],
                        rows: filteredFiles.map((f) {
                          return DataRow(
                            cells: [
                              DataCell(Text(f.name)),
                              DataCell(Text(f.mimeType)),
                              DataCell(Text(f.size.toString())),
                              DataCell(Text(f.modified.toString())),
                              DataCell(Text('${f.hash.substring(0, 10)}...')),
                              DataCell(
                                f.isDuplicate
                                    ? const Icon(
                                        Icons.warning,
                                        color: Colors.red,
                                      )
                                    : const Icon(
                                        Icons.check,
                                        color: Colors.green,
                                      ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
