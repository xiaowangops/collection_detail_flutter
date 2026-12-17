import 'dart:convert';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import '../models/detail_content.dart';
import '../models/detail_data.dart';
import '../models/farm.dart';
import 'detail_repository.dart';

/// Web 实现（仅用于本机预览）：数据存在 localStorage，图片存内存 data URL。
class WebDetailRepository implements DetailRepository {
  static const String _key = 'collection_detail.json';

  final Map<String, String> _imageCache = {};

  @override
  Future<List<Farm>> loadFarms() async {
    try {
      final raw = web.window.localStorage.getItem(_key);
      if (raw == null || raw.isEmpty) return defaultFarms();
      final decoded = jsonDecode(raw);
      final list = decoded is Map ? decoded['farms'] : decoded;
      if (list is! List) return defaultFarms();
      final farms = list
          .whereType<Map>()
          .map((e) => Farm.fromMap(Map<String, dynamic>.from(e)))
          .toList();
      return farms.isEmpty ? defaultFarms() : farms;
    } catch (_) {
      return defaultFarms();
    }
  }

  @override
  Future<void> saveFarms(List<Farm> farms) async {
    try {
      web.window.localStorage.setItem(
        _key,
        jsonEncode({'farms': farms.map((f) => f.toMap()).toList()}),
      );
    } catch (_) {
      // 忽略
    }
  }

  @override
  String exportFarms(List<Farm> farms) => const JsonEncoder.withIndent('  ')
      .convert({'farms': farms.map((f) => f.toMap()).toList()});

  @override
  List<Farm>? importFarms(String text) {
    try {
      final decoded = jsonDecode(text);
      final list = decoded is Map ? decoded['farms'] : decoded;
      if (list is! List) return null;
      return list
          .whereType<Map>()
          .map((e) => Farm.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> importPhoto(String sourcePath) async => sourcePath;

  @override
  Future<String?> saveSignature(Uint8List bytes) async {
    final key = 'mem_${DateTime.now().microsecondsSinceEpoch}.png';
    _imageCache[key] = 'data:image/png;base64,${base64Encode(bytes)}';
    return key;
  }

  @override
  Future<void> deletePhoto(String path) async {
    _imageCache.remove(path);
  }
}

DetailRepository createRepository() => WebDetailRepository();
