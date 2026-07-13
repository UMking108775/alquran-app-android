import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:archive/archive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart'; // Needed for system DB path
import '../models/quran_script_config.dart';

/// Service for downloading and managing Quran scripts from Backblaze
class ScriptDownloadService {
  static final ScriptDownloadService _instance =
      ScriptDownloadService._internal();
  factory ScriptDownloadService() => _instance;
  ScriptDownloadService._internal();

  // Backblaze Direct Download URLs
  static const Map<QuranScriptType, String> _scriptUrls = {
    QuranScriptType.mushafMadani:
        'https://f005.backblazeb2.com/file/alquran-bucket/mushaf-madani-script.zip',
    QuranScriptType.mushafClassic:
        'https://f005.backblazeb2.com/file/alquran-bucket/mushaf-classic-script.zip',
    QuranScriptType.mushafTajweed:
        'https://f005.backblazeb2.com/file/alquran-bucket/mushaf-tajweed-script.zip',
    QuranScriptType.indopak:
        'https://f005.backblazeb2.com/file/alquran-bucket/indopak-script.zip',
  };

  // Local size estimates (MB)
  static const Map<QuranScriptType, double> scriptSizes = {
    QuranScriptType.mushafMadani: 123.49,
    QuranScriptType.mushafClassic: 76.27,
    QuranScriptType.mushafTajweed: 85.0,
    QuranScriptType.indopak: 121.13,
  };

  /// Get the base directory for downloaded scripts (pages only)
  Future<Directory> get _scriptsStorageDirectory async {
    final appDir = await getApplicationDocumentsDirectory();
    final scriptsDir = Directory(path.join(appDir.path, 'quran_scripts'));
    if (!await scriptsDir.exists()) {
      await scriptsDir.create(recursive: true);
    }
    return scriptsDir;
  }

  /// Check if a script is fully downloaded and installed
  Future<bool> isScriptDownloaded(QuranScriptType script) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'script_downloaded_${script.name}';
    final isMarkedDownloaded = prefs.getBool(key) ?? false;

    if (!isMarkedDownloaded) return false;

    // Check Pages Folder
    final pagesPath = await getPagesFolderPath(script);
    if (pagesPath == null || !await Directory(pagesPath).exists()) return false;

    // Check Database File in System DB path
    final dbPath = await getDatabasePath(script);
    if (dbPath == null || !await File(dbPath).exists()) return false;

    return true;
  }

  /// Get local path for pages folder
  Future<String?> getPagesFolderPath(QuranScriptType script) async {
    final scriptsDir = await _scriptsStorageDirectory;
    final folderName = script.localFolderName;
    final pagesDir = path.join(scriptsDir.path, folderName, 'pages');
    return pagesDir; // We expect pages to be in 'quran_scripts/<script>/pages'
  }

  /// Get the database file path (System location)
  Future<String?> getDatabasePath(QuranScriptType script) async {
    final dbDirPath = await getDatabasesPath();
    return path.join(dbDirPath, script.databaseName);
  }

  /// Download and install a script
  Future<void> downloadScript(
    QuranScriptType script,
    void Function(double progress)? onProgress,
  ) async {
    final url = _scriptUrls[script]!;

    try {
      final httpClient = HttpClient();
      final request = await httpClient.getUrl(Uri.parse(url));
      final response = await request.close();

      if (response.statusCode != 200) {
        httpClient.close();
        throw Exception('Failed to download script: ${response.statusCode}');
      }

      final contentLength = response.contentLength;
      final scriptsDir = await _scriptsStorageDirectory;
      final zipFile = File(path.join(scriptsDir.path, '${script.name}.zip'));

      // Download
      final sink = zipFile.openWrite();
      int receivedBytes = 0;

      await for (final chunk in response) {
        sink.add(chunk);
        receivedBytes += chunk.length;
        if (contentLength > 0 && onProgress != null) {
          onProgress((receivedBytes / contentLength) * 0.8);
        }
      }
      await sink.close();
      httpClient.close();

      // Extract
      onProgress?.call(0.85);
      await _installScript(zipFile, script);

      // Clean up
      onProgress?.call(0.95);
      await zipFile.delete();

      // Mark as downloaded
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('script_downloaded_${script.name}', true);

      onProgress?.call(1.0);
    } catch (e) {
      debugPrint('Error downloading script: $e');
      rethrow;
    }
  }

  /// Extract ZIP and place files in correct locations
  /// ZIP Structure:
  ///   database/ayahinfo_*.db
  ///   pages/*.png
  Future<void> _installScript(File zipFile, QuranScriptType script) async {
    final bytes = await zipFile.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    final scriptsDir = await _scriptsStorageDirectory;
    final scriptRoot = Directory(
      path.join(scriptsDir.path, script.localFolderName),
    );
    final pagesDestDir = Directory(path.join(scriptRoot.path, 'pages'));

    // Prepare Pages Directory
    if (await pagesDestDir.exists()) {
      await pagesDestDir.delete(recursive: true);
    }
    await pagesDestDir.create(recursive: true);

    // Prepare Database Destination
    final sysDbPath = await getDatabasesPath();
    final dbDestFile = File(path.join(sysDbPath, script.databaseName));

    for (final file in archive) {
      if (!file.isFile) continue;

      final lowerName = file.name.toLowerCase();

      // 1. Is it a database file? (Indicated by 'database/' folder or .db extension and matching name)
      // ZIP structure says 'database/ayahinfo...'.
      // Also checking filename match for safety.
      if (lowerName.contains('database') && lowerName.contains('.db')) {
        // Verify it matches expected DB name
        if (lowerName.contains(script.databaseName.toLowerCase())) {
          // Write to System DB Path
          await dbDestFile.writeAsBytes(file.content as List<int>);
        }
      }
      // 2. Is it a page image? (Indicated by 'pages/' folder)
      else if (lowerName.contains('pages/') &&
          (lowerName.endsWith('.png') || lowerName.endsWith('.jpg'))) {
        // Extract to pages folder (flat structure inside pages/ ?)
        // ZIP might be pages/page001.png
        final fileName = path.basename(file.name);
        final outFile = File(path.join(pagesDestDir.path, fileName));
        await outFile.writeAsBytes(file.content as List<int>);
      }
    }
  }

  /// Delete a downloaded script
  Future<void> deleteScript(QuranScriptType script) async {
    // Delete Pages
    final pagesPath = await getPagesFolderPath(script);
    if (pagesPath != null) {
      // Delete parent of pages (script folder)
      final pagesDir = Directory(pagesPath);
      if (await pagesDir.exists()) {
        // Go up one level to delete 'mushaf_madani_script' folder
        final scriptFolder = pagesDir.parent;
        if (await scriptFolder.exists()) {
          await scriptFolder.delete(recursive: true);
        }
      }
    }

    // Delete Database
    final dbPath = await getDatabasePath(script);
    if (dbPath != null) {
      final dbFile = File(dbPath);
      if (await dbFile.exists()) {
        await dbFile.delete();
      }
    }

    // Remove download marker
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('script_downloaded_${script.name}');
  }

  /// Get size of a script in MB
  double getScriptSize(QuranScriptType script) {
    return scriptSizes[script] ?? 0.0;
  }

  /// Get total downloaded scripts size
  Future<double> getTotalDownloadedSize() async {
    double total = 0;
    for (final script in QuranScriptType.values) {
      if (await isScriptDownloaded(script)) {
        total += getScriptSize(script);
      }
    }
    return total;
  }
}
