import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

class CachedTileProvider extends TileProvider {
  static String? cachePath;

  static Future<void> initialize() async {
    if (cachePath != null) return;
    try {
      final directory = await getApplicationDocumentsDirectory();
      cachePath = '${directory.path}/map_cache';
      await Directory(cachePath!).create(recursive: true);
    } catch (e) {
      debugPrint('Error initializing map cache: $e');
    }
  }

  CachedTileProvider();

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    final String url = getTileUrl(coordinates, options);
    
    if (cachePath == null) {
      return NetworkImage(url, headers: headers);
    }

    final String tileFilePath = '$cachePath/${coordinates.z}/${coordinates.x}_${coordinates.y}.png';
    final File tileFile = File(tileFilePath);

    if (tileFile.existsSync()) {
      return FileImage(tileFile);
    } else {
      // Download tile in background
      _downloadAndSaveTile(url, tileFile);
      return NetworkImage(url, headers: headers);
    }
  }

  void _downloadAndSaveTile(String url, File file) async {
    try {
      await file.parent.create(recursive: true);
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
      }
    } catch (_) {
      // Ignore caching failures (e.g. offline, timeout)
    }
  }
}
