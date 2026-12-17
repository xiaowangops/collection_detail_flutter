import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'local_image_io.dart'
    if (dart.library.js_interop) 'local_image_web.dart';

/// 平台无关的本地图片组件。
///
/// - data URL（Web 内存缓存）→ Image.memory
/// - http(s) → Image.network
/// - 移动端绝对路径 → Image.file
/// - builtin: → 调用方自行处理占位图
class LocalImage extends StatelessWidget {
  const LocalImage({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.errorBuilder,
  });

  final String source;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;

  @override
  Widget build(BuildContext context) {
    if (source.startsWith('data:')) {
      return Image.memory(
        _decodeDataUrl(source),
        fit: fit,
        width: width,
        height: height,
        errorBuilder: errorBuilder,
      );
    }
    if (source.startsWith('http://') || source.startsWith('https://')) {
      return Image.network(
        source,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: errorBuilder,
      );
    }
    return buildFileImage(
      source,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: errorBuilder,
    );
  }
}

/// 解析 data URL 为字节
Uint8List _decodeDataUrl(String dataUrl) {
  final comma = dataUrl.indexOf(',');
  if (comma < 0) return Uint8List(0);
  try {
    return base64Decode(dataUrl.substring(comma + 1));
  } catch (_) {
    return Uint8List(0);
  }
}
