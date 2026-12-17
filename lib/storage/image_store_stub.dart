import 'image_store.dart';

/// 占位实现：仅在不支持的平台编译时使用。
ImageStore createImageStore() => throw UnsupportedError('当前平台不支持图片存储');
