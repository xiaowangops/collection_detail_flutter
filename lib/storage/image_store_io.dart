import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'image_store.dart';

/// 移动端实现：图片复制到应用私有目录，离线可长期显示。
class IoImageStore implements ImageStore {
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
  Future<String> saveBytes(Uint8List bytes, {String extension = 'jpg'}) async {
    final dir = await _photoDir();
    final target =
        File('${dir.path}/img_${DateTime.now().microsecondsSinceEpoch}.$extension');
    await target.writeAsBytes(bytes, flush: true);
    return target.path;
  }

  @override
  Future<String> saveFile(String sourcePath) async {
    final dir = await _photoDir();
    final dot = sourcePath.lastIndexOf('.');
    final ext = dot > 0 ? sourcePath.substring(dot) : '.jpg';
    final target =
        File('${dir.path}/img_${DateTime.now().microsecondsSinceEpoch}$ext');
    await target.writeAsBytes(await File(sourcePath).readAsBytes(), flush: true);
    return target.path;
  }

  @override
  Future<void> delete(String reference) async {
    try {
      final dir = await _photoDir();
      final file = File(reference);
      if (file.parent.path == dir.path && await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // 忽略
    }
  }

  @override
  Future<String> reference(String source) async => source;
}

ImageStore createImageStore() => IoImageStore();
