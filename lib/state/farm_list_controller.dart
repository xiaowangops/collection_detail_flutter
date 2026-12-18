import 'package:flutter/foundation.dart';

import '../models/detail_content.dart';
import '../models/detail_data.dart';
import '../models/farm.dart';
import '../storage/detail_repository.dart';

/// 养殖场列表页的状态
class FarmListState {
  const FarmListState({
    this.farms = const [],
    this.loading = true,
    this.toast,
  });

  final List<Farm> farms;
  final bool loading;
  final String? toast;

  FarmListState copyWith({
    List<Farm>? farms,
    bool? loading,
    String? toast,
    bool clearToast = false,
  }) {
    return FarmListState(
      farms: farms ?? this.farms,
      loading: loading ?? this.loading,
      toast: clearToast ? null : (toast ?? this.toast),
    );
  }
}

/// 管理全部养殖场：增删改查 + 持久化
class FarmListController extends ChangeNotifier {
  FarmListController({DetailRepository? repository})
      : _repository = repository ?? createDetailRepository() {
    _load();
  }

  final DetailRepository _repository;

  List<Farm> _farms = const [];
  bool _loading = true;
  String? _toast;

  /// 加载完成前是否已经发生过用户操作。
  /// 若已操作，则异步加载的结果不再覆盖当前列表（避免新加的养殖场被覆盖掉）。
  bool _mutated = false;

  /// 自增序号，保证同一微秒内创建的养殖场 id 也不重复
  int _idSeed = 0;

  String _newFarmId() {
    _idSeed++;
    return 'farm_${DateTime.now().microsecondsSinceEpoch}_$_idSeed';
  }

  List<Farm> get farms => _farms;
  bool get loading => _loading;
  String? get toast => _toast;

  Future<void> _load() async {
    final loaded = await _repository.loadFarms();
    // 若加载期间用户已有操作，不要用加载结果覆盖
    if (!_mutated) {
      _farms = loaded;
    }
    _loading = false;
    notifyListeners();
  }

  Farm? findById(String id) {
    for (final farm in _farms) {
      if (farm.id == id) return farm;
    }
    return null;
  }

  // ---------- 新增 ----------

  /// 新增养殖场，返回新养殖场（已进入编辑页）
  Farm addFarm({
    String name = '',
    String contact = '',
    String phone = '',
    String address = '',
  }) {
    _mutated = true;
    final id = _newFarmId();
    final finalName = name.trim().isEmpty ? '新建养殖场' : name.trim();
    final farm = Farm(
      id: id,
      name: finalName,
      contact: contact.trim(),
      phone: phone.trim(),
      address: address.trim(),
      reportCount: '',
      receiveCount: '',
      // 详情页头部显示的公司名/联系人/电话/地址来自 DetailData，这里先同步好
      data: DetailContent.defaultData()
          .withValue(DetailContent.keyFarmName, finalName)
          .withValue(DetailContent.keyFarmContact, contact.trim())
          .withValue(DetailContent.keyFarmPhone, phone.trim())
          .withValue(DetailContent.keyFarmAddress, address.trim()),
    );
    _farms = [..._farms, farm];
    notifyListeners();
    _persist();
    return farm;
  }

  // ---------- 删除 ----------

  void removeFarm(String id) {
    _mutated = true;
    _farms = _farms.where((f) => f.id != id).toList();
    notifyListeners();
    _persist();
    showToast('已删除养殖场');
  }

  // ---------- 修改 ----------

  /// 更新养殖场的基本信息
  void updateFarmInfo(
    String id, {
    String? name,
    String? contact,
    String? phone,
    String? address,
    String? reportCount,
    String? receiveCount,
  }) {
    _mutated = true;
    _farms = _farms
        .map((f) {
          if (f.id != id) return f;
          final updated = f.copyWith(
            name: name,
            contact: contact,
            phone: phone,
            address: address,
            reportCount: reportCount,
            receiveCount: receiveCount,
          );
          // 同步详情页头部用的公司名/联系人/电话/地址
          var data = updated.data;
          if (name != null) {
            data = data.withValue(DetailContent.keyFarmName, name);
          }
          if (contact != null) {
            data = data.withValue(DetailContent.keyFarmContact, contact);
          }
          if (phone != null) {
            data = data.withValue(DetailContent.keyFarmPhone, phone);
          }
          if (address != null) {
            data = data.withValue(DetailContent.keyFarmAddress, address);
          }
          return updated.copyWith(data: data);
        })
        .toList();
    notifyListeners();
    _persist();
  }

  /// 更新某个养殖场的收集详情数据
  void updateFarmData(String id, DetailData data) {
    _mutated = true;
    _farms = _farms
        .map((f) {
          if (f.id != id) return f;
          // 详情页里改了公司名/联系人/电话/地址时，同步回列表项
          final name = data.value(DetailContent.keyFarmName);
          final contact = data.value(DetailContent.keyFarmContact);
          final phone = data.value(DetailContent.keyFarmPhone);
          final address = data.value(DetailContent.keyFarmAddress);
          return f.copyWith(
            data: data,
            name: name.isEmpty ? f.name : name,
            contact: contact,
            phone: phone,
            address: address,
          );
        })
        .toList();
    notifyListeners();
    _persist();
  }

  // ---------- 导入导出 ----------

  String exportJson() => _repository.exportFarms(_farms);

  bool importJson(String text) {
    final parsed = _repository.importFarms(text);
    if (parsed == null) {
      showToast('JSON 格式错误，导入失败');
      return false;
    }
    _mutated = true;
    _farms = parsed;
    notifyListeners();
    _persist();
    showToast('导入成功，共 ${parsed.length} 个养殖场');
    return true;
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

  void _persist() {
    _repository.saveFarms(_farms);
  }
}
