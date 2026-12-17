import 'dart:convert';
import 'dart:typed_data';

import 'image_store.dart';

/// Web 实现：图片以 data URL 形式存在内存里（浏览器端刷新后失效，仅用于预览）。
class WebImageStore implements ImageStore {
  static final Map<String, String> _cache = {};

  @override
  Future<String> saveBytes(Uint8List bytes, {String extension = 'jpg'}) async {
    final key = 'mem_${DateTime.now().microsecondsSinceEpoch}.$extension';
    final mime = extension == 'png' ? 'image/png' : 'image/jpeg';
    _cache[key] = 'data:$mime;base64,${base64Encode(bytes)}';
    return key;
  }

  @override
  Future<String> saveFile(String sourcePath) async => sourcePath;

  @override
  Future<void> delete(String reference) async {
    _cache.remove(reference);
  }

  @override
  Future<String> reference(String source) async =>
      _cache[source] ?? source;
}

ImageStore createImageStore() => WebImageStore();
