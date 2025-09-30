import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test_app/models/scan_state.dart';

import 'models/log_state.dart';
import 'models/source_state.dart';
import 'pages/pick_files_page.dart';
import 'pages/logs_page.dart';
import 'pages/scan_page.dart';
import 'pages/results_page.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SourceState()),
        ChangeNotifierProvider(create: (_) => LogState()),
      ],
      builder: (context, child) {
        return ChangeNotifierProvider(
          create: (_) => ScanState(context.read<LogState>()),
          child: const MyApp(),
        );
      },
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(),
      home: PickFilesPage(),
      routes: {
        '/pick_files': (context) => const PickFilesPage(),
        '/scan': (context) => const ScanPage(),
        '/results': (context) => const ResultPage(),
        '/logs': (context) => const LogsPage(),
      },
    );
  }
}
