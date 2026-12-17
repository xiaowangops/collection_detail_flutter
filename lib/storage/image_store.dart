import 'dart:typed_data';

/// 平台无关的图片存取接口。
/// - 移动端（Android/iOS）：文件落在应用私有目录
/// - Web：用内存缓存 + data URL
abstract class ImageStore {
  /// 保存图片字节，返回可在 <img> 中显示的引用（移动端是路径，Web 是 data URL）
  Future<String> saveBytes(Uint8List bytes, {String extension = 'jpg'});

  /// 保存已有的图片文件（移动端）
  Future<String> saveFile(String sourcePath);

  /// 删除
  Future<void> delete(String reference);

  /// 读取为可显示的引用
  Future<String> reference(String source);
}
