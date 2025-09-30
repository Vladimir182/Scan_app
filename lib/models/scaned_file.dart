import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb

// For Web we use Uint8List
// For mobile platforms we use File from dart:io
import 'dart:io' show File;

class ScannedFile {
  final String name;
  final String path;
  final String mimeType;
  final int size;
  final DateTime modified;
  final String hash;
  bool isDuplicate = false;

  ScannedFile({
    required this.name,
    required this.path,
    required this.mimeType,
    required this.size,
    required this.modified,
    required this.hash,
  });

  // Create ScannedFile from path
  static Future<ScannedFile> fromPath(String path) async {
    if (kIsWeb) {
      // On Web path cannot be treated as File, use a placeholder
      final name = path.split('/').last;
      final bytes = Uint8List.fromList(utf8.encode(name)); // placeholder
      final hash = sha256.convert(bytes).toString();
      return ScannedFile(
        name: name,
        path: path,
        mimeType: 'unknown/web',
        size: bytes.length,
        modified: DateTime.now(),
        hash: hash,
      );
    } else {
      final file = File(path);
      final stat = await file.stat();
      final bytes = await file.readAsBytes();
      final hash = sha256.convert(bytes).toString();

      final extension = path.split('.').last.toLowerCase();
      String mimeType = _mimeFromExtension(extension);

      return ScannedFile(
        name: file.uri.pathSegments.last,
        path: path,
        mimeType: mimeType,
        size: stat.size,
        modified: stat.modified,
        hash: hash,
      );
    }
  }

  // Determine MIME type based on file extension
  static String _mimeFromExtension(String ext) {
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'txt':
        return 'text/plain';
      case 'pdf':
        return 'application/pdf';
      case 'mp4':
        return 'video/mp4';
      default:
        return 'application/octet-stream';
    }
  }
}
