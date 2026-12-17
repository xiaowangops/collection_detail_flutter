import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../models/detail_content.dart';
import '../models/detail_data.dart';
import '../storage/detail_repository.dart';

/// 当前页面状态
class DetailUiState {
  const DetailUiState({
    this.data = const DetailData(),
    this.expandedSections = const {'sec_collect'},
    this.toast,
  });

  final DetailData data;
  final Set<String> expandedSections;
  final String? toast;

  DetailUiState copyWith({
    DetailData? data,
    Set<String>? expandedSections,
    String? toast,
    bool clearToast = false,
  }) {
    return DetailUiState(
      data: data ?? this.data,
      expandedSections: expandedSections ?? this.expandedSections,
      toast: clearToast ? null : (toast ?? this.toast),
    );
  }
}

/// 某个养殖场的「收集详情」页面状态。
///
/// 数据变更通过 [onChanged] 回传给上层（养殖场列表），由上层统一持久化。
class DetailController extends ChangeNotifier {
  DetailController({
    DetailData? initialData,
    DetailRepository? repository,
    this.onChanged,
  })  : _repository = repository ?? createDetailRepository(),
        _data = initialData ?? DetailContent.defaultData();

  final DetailRepository _repository;

  /// 数据变化回调（回传整个 DetailData）
  final void Function(DetailData data)? onChanged;

  late DetailData _data;
  Set<String> _expanded = {'sec_collect'};
  String? _toast;

  DetailData get data => _data;
  Set<String> get expandedSections => _expanded;
  String? get toast => _toast;

  /// 外部（如从养殖场列表切换）整体替换数据
  void replaceData(DetailData data) {
    _data = data;
    notifyListeners();
  }

  // ---------- 普通字段 ----------

  void updateValue(String key, String value) {
    _data = _data.withValue(key, value);
    notifyListeners();
    onChanged?.call(_data);
  }

  // ---------- 照片 ----------

  Future<void> addPhotos(String groupKey, List<String> paths) async {
    if (paths.isEmpty) return;
    final imported = <String>[];
    for (final path in paths) {
      final saved = await _repository.importPhoto(path);
      if (saved != null) imported.add(saved);
    }
    if (imported.isEmpty) {
      showToast('图片导入失败');
      return;
    }
    _data = _data.withPhotos(groupKey, [..._data.photoList(groupKey), ...imported]);
    notifyListeners();
    onChanged?.call(_data);
  }

  Future<void> removePhoto(String groupKey, String path) async {
    _data = _data.withPhotos(
        groupKey, _data.photoList(groupKey).where((p) => p != path).toList());
    notifyListeners();
    onChanged?.call(_data);
    await _repository.deletePhoto(path);
  }

  // ---------- 签名 ----------

  Future<void> setSignatureFromFile(String key, String path) async {
    final saved = await _repository.importPhoto(path);
    if (saved == null) {
      showToast('图片导入失败');
      return;
    }
    updateValue(key, saved);
  }

  Future<void> setSignatureBytes(String key, List<int> bytes) async {
    final saved = await _repository.saveSignature(
        bytes is Uint8List ? bytes : Uint8List.fromList(bytes));
    if (saved == null) {
      showToast('签名保存失败');
      return;
    }
    updateValue(key, saved);
  }

  // ---------- 分组展开 ----------

  void toggleSection(String sectionId) {
    final next = {..._expanded};
    if (!next.remove(sectionId)) next.add(sectionId);
    _expanded = next;
    notifyListeners();
  }

  // ---------- 批量 / 导入导出 ----------

  void applyAll(Map<String, String> values) {
    var next = _data;
    values.forEach((key, value) => next = next.withValue(key, value));
    _data = next;
    notifyListeners();
    onChanged?.call(_data);
    showToast('已保存');
  }

  /// 导出当前养殖场的收集详情
  String exportJson() => _data.toJson();

  /// 导入收集详情（格式错误时返回 false）
  bool importJson(String text) {
    final parsed = DetailData.fromJson(text);
    if (parsed.values.isEmpty && parsed.photos.isEmpty) {
      showToast('JSON 格式错误，导入失败');
      return false;
    }
    _data = parsed;
    notifyListeners();
    onChanged?.call(_data);
    showToast('导入成功');
    return true;
  }

  void resetToDefault() {
    _data = DetailContent.defaultData();
    notifyListeners();
    onChanged?.call(_data);
    showToast('已恢复默认示例数据');
  }

  void showToast(String message) {
    _toast = message;
    notifyListeners();
  }

  void consumeToast() {
    if (_toast == null) return;
    _toast = null;
    notifyListeners();
  }
}
