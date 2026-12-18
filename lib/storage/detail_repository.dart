import 'dart:typed_data';

import '../models/detail_content.dart';
import '../models/farm.dart';
import 'detail_repository_stub.dart'
    if (dart.library.io) 'detail_repository_io.dart'
    if (dart.library.js_interop) 'detail_repository_web.dart';

/// 本地数据仓库接口：全部数据保存在本机，完全离线，不涉及任何网络请求。
///
/// - 移动端（Android/iOS）：文件落在应用私有目录
/// - Web：落在浏览器 localStorage（仅用于本机预览）
abstract class DetailRepository {
  /// 读取全部养殖场
  Future<List<Farm>> loadFarms();

  /// 保存全部养殖场
  Future<void> saveFarms(List<Farm> farms);

  /// 导出为 JSON 文本
  String exportFarms(List<Farm> farms);

  /// 从 JSON 文本导入
  List<Farm>? importFarms(String text);

  /// 导入图片（移动端复制到私有目录），返回可用于显示的引用
  Future<String?> importPhoto(String sourcePath);

  /// 保存手写签名生成的图片
  Future<String?> saveSignature(Uint8List bytes);

  Future<void> deletePhoto(String path);
}

/// 创建当前平台的仓库实现
DetailRepository createDetailRepository() => createRepository();

/// 默认示例数据：一个「李建华养殖场」
List<Farm> defaultFarms() => [
      Farm(
        id: 'farm_lijianhua',
        name: DetailContent.defaultValues[DetailContent.keyFarmName] ?? '李建华养殖场',
        contact: DetailContent.defaultValues[DetailContent.keyFarmContact] ?? '',
        phone: DetailContent.defaultValues[DetailContent.keyFarmPhone] ?? '',
        address: DetailContent.defaultValues[DetailContent.keyFarmAddress] ?? '',
        reportCount: '12',
        receiveCount: '12',
        data: DetailContent.defaultData(),
      ),
    ];
