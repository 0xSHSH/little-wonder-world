import 'dart:typed_data';
import 'package:flutter/services.dart';

typedef AssetLoader = Future<ByteData> Function(String path);

/// Loads bundled audio once and remembers misses, so a missing placeholder file costs one failed
/// lookup, never an exception in gameplay.
class SoundBank {
  SoundBank(this._loader);
  final AssetLoader _loader;
  final Map<String, Uint8List?> _cache = {};
  int loads = 0;

  Future<Uint8List?> asset(String path) async {
    if (_cache.containsKey(path)) return _cache[path];
    loads++;
    try {
      final d = await _loader(path);
      _cache[path] = d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes);
    } catch (_) {
      _cache[path] = null;
    }
    return _cache[path];
  }
}
