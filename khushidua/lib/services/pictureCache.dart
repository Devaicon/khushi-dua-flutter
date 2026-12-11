import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Keeps category and section pictures on disk, so they show the moment a
/// screen opens instead of being downloaded again on every launch.
///
/// Files are keyed by their download URL. The admin panel uploads a changed
/// picture under a new name, so a new picture always means a new URL and a
/// cached file never goes stale.
abstract final class PictureCache {
  static Directory? _dir;

  /// URLs known to be on disk, so [fileFor] doesn't touch the disk for them.
  static final Set<String> _ready = {};

  static final Map<String, Future<File>> _inFlight = {};

  /// Finds the cache folder. Call once before runApp; until it is done,
  /// pictures are simply downloaded.
  static Future<void> init() async {
    try {
      final base = await getApplicationSupportDirectory();
      final dir = Directory('${base.path}/pictures');
      await dir.create(recursive: true);
      _dir = dir;
    } catch (e) {
      debugPrint('PictureCache unavailable: $e');
    }
  }

  /// The picture at [url] if it is already on disk, else null.
  static File? fileFor(String url) {
    final dir = _dir;
    if (dir == null || url.isEmpty) return null;
    final file = File('${dir.path}/${_key(url)}');
    if (_ready.contains(url)) return file;
    if (file.existsSync()) {
      _ready.add(url);
      return file;
    }
    return null;
  }

  /// The picture at [url] on disk, downloading it first if need be. Throws
  /// when it can't be fetched.
  static Future<File> fetch(String url) {
    final cached = fileFor(url);
    if (cached != null) return Future.value(cached);
    return _inFlight[url] ??= _download(url).whenComplete(
      () => _inFlight.remove(url),
    );
  }

  static Future<File> _download(String url) async {
    final dir = _dir;
    if (dir == null) throw StateError('PictureCache not initialised');
    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
      throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
    }
    final key = _key(url);
    // Write to a temporary name first, so a half-written file is never
    // taken for a cached one.
    final temp = File('${dir.path}/$key.part');
    await temp.writeAsBytes(response.bodyBytes, flush: true);
    final file = await temp.rename('${dir.path}/$key');
    _ready.add(url);
    return file;
  }

  /// Downloads every picture in [urls] not yet on disk, a few at a time, then
  /// deletes old cached pictures no longer in use. Never throws.
  static Future<void> prefetch(Iterable<String> urls) async {
    if (_dir == null) return;
    final wanted = {for (final u in urls) if (u.isNotEmpty) u};
    final queue = [for (final u in wanted) if (fileFor(u) == null) u];
    Future<void> worker() async {
      while (queue.isNotEmpty) {
        final url = queue.removeLast();
        try {
          await fetch(url);
        } catch (e) {
          debugPrint('PictureCache: could not prefetch: $e');
        }
      }
    }

    await Future.wait([for (var i = 0; i < 4; i++) worker()]);
    await _prune({for (final u in wanted) _key(u)});
  }

  static Future<void> _prune(Set<String> keep) async {
    final dir = _dir;
    if (dir == null || keep.isEmpty) return;
    try {
      await for (final entity in dir.list()) {
        final name = entity.uri.pathSegments.last;
        if (entity is! File || keep.contains(name)) continue;
        // Other screens' pictures share the folder: only drop what nothing
        // has written in a month.
        final age = DateTime.now().difference(await entity.lastModified());
        if (age > const Duration(days: 30)) {
          await entity.delete();
        }
      }
    } catch (e) {
      debugPrint('PictureCache: prune failed: $e');
    }
  }

  /// A file name for [url]: 64-bit FNV-1a in hex, stable across launches
  /// (unlike `String.hashCode`), keeping `.svg` so the type is known.
  static String _key(String url) {
    // Ints wrap at 64 bits, which is the modulus FNV wants.
    var hash = 0xcbf29ce484222325;
    for (final unit in url.codeUnits) {
      hash ^= unit;
      hash *= 0x100000001b3;
    }
    String half(int v) => (v & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
    final hex = '${half(hash >>> 32)}${half(hash)}';
    final svg = Uri.tryParse(url)?.path.toLowerCase().endsWith('.svg') ?? false;
    return svg ? '$hex.svg' : hex;
  }
}
