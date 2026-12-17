import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../models/detail_content.dart';
import '../models/detail_data.dart';
import '../models/farm.dart';
import 'detail_repository.dart';

/// 移动端实现（Android / iOS）：数据与图片都落在应用私有目录。
class IoDetailRepository implements DetailRepository {
  static const String _fileName = 'collection_detail.json';
  static const String _photoDirName = 'photos';

  Directory? _root;

  Future<Directory> _rootDir() async {
    if (_root != null) return _root!;
    final dir = await getApplicationSupportDirectory();
    _root = dir;
    return dir;
  }

  Future<Directory> _photoDir() async {
    final root = await _rootDir();
    final dir = Directory('${root.path}/$_photoDirName');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  @override
  Future<List<Farm>> loadFarms() async {
    try {
      final root = await _rootDir();
      final file = File('${root.path}/$_fileName');
      if (!await file.exists()) return defaultFarms();
      final text = await file.readAsString();
      final decoded = jsonDecode(text);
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
      final root = await _rootDir();
      final file = File('${root.path}/$_fileName');
      await file.writeAsString(
        jsonEncode({'farms': farms.map((f) => f.toMap()).toList()}),
        flush: true,
      );
    } catch (_) {
      // 存储失败时静默忽略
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
  Future<String?> importPhoto(String sourcePath) async {
    try {
      final dir = await _photoDir();
      final dot = sourcePath.lastIndexOf('.');
      final ext = dot > 0 ? sourcePath.substring(dot) : '.jpg';
      final target =
          File('${dir.path}/photo_${DateTime.now().microsecondsSinceEpoch}$ext');
      await target.writeAsBytes(await File(sourcePath).readAsBytes(), flush: true);
      return target.path;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> saveSignature(Uint8List bytes) async {
    try {
      final dir = await _photoDir();
      final target =
          File('${dir.path}/sign_${DateTime.now().microsecondsSinceEpoch}.png');
      await target.writeAsBytes(bytes, flush: true);
      return target.path;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> deletePhoto(String path) async {
    try {
      final dir = await _photoDir();
      final file = File(path);
      if (file.parent.path == dir.path && await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // 忽略
    }
  }
}

DetailRepository createRepository() => IoDetailRepository();
