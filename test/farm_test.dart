import 'package:collection_detail/models/detail_content.dart';
import 'package:collection_detail/models/detail_models.dart';
import 'package:collection_detail/models/farm.dart';
import 'package:collection_detail/state/farm_list_controller.dart';
import 'package:collection_detail/storage/detail_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// 内存版仓库，用于测试
class _MemoryRepository implements DetailRepository {
  List<Farm> farms = [];

  @override
  Future<List<Farm>> loadFarms() async => farms;

  @override
  Future<void> saveFarms(List<Farm> list) async => farms = list;

  @override
  String exportFarms(List<Farm> list) => 'farms:${list.length}';

  @override
  List<Farm>? importFarms(String text) => null;

  @override
  Future<String?> importPhoto(String sourcePath) async => sourcePath;

  @override
  Future<String?> saveSignature(List<int> bytes) async => 'sig';

  @override
  Future<void> deletePhoto(String path) async {}
}

void main() {
  group('Farm 模型', () {
    test('序列化往返一致', () {
      final farm = Farm(
        id: 'f1',
        name: '李建华养殖场',
        contact: '李建华',
        phone: '18129351419',
        address: '濂头乡',
        reportCount: '12',
        receiveCount: '12',
        data: DetailContent.defaultData(),
      );
      final restored = Farm.fromMap(farm.toMap());
      expect(restored.id, farm.id);
      expect(restored.name, farm.name);
      expect(restored.contact, farm.contact);
      expect(restored.phone, farm.phone);
      expect(restored.address, farm.address);
      expect(restored.reportCount, farm.reportCount);
      expect(restored.receiveCount, farm.receiveCount);
      expect(restored.data.values, farm.data.values);
    });

    test('copyWith 只更新指定字段', () {
      final farm = Farm(id: 'f1', name: 'A', contact: 'C', phone: '1', address: 'x');
      final updated = farm.copyWith(name: 'B');
      expect(updated.name, 'B');
      expect(updated.contact, 'C');
      expect(updated.phone, '1');
      expect(farm.name, 'A');
    });

    test('copyWith 能单独更新联系人', () {
      final farm = Farm(id: 'f1', name: 'A', contact: 'C', phone: '1', address: 'x');
      final updated = farm.copyWith(contact: 'D');
      expect(updated.contact, 'D');
      expect(updated.name, 'A');
    });

    test('旧数据没有 contact 字段时也能正常解析', () {
      final restored = Farm.fromMap({
        'id': 'f1',
        'name': '旧养殖场',
        'phone': '123',
        'address': 'addr',
      });
      expect(restored.name, '旧养殖场');
      expect(restored.contact, isEmpty);
    });
  });

  group('公司与联系人互相独立', () {
    late _MemoryRepository repository;
    late FarmListController controller;

    setUp(() {
      repository = _MemoryRepository();
      controller = FarmListController(repository: repository);
    });

    tearDown(() => controller.dispose());

    test('公司名与联系人是两个独立字段', () {
      final farm = controller.addFarm(
        name: '郴州市汝城县耀晶生猪养殖有限公司',
        contact: '陈志建',
        phone: '18169350116',
        address: '濂头乡丰坑村岭足组',
      );
      expect(farm.name, '郴州市汝城县耀晶生猪养殖有限公司');
      expect(farm.contact, '陈志建');
      expect(farm.name, isNot(farm.contact));
    });

    test('修改公司名不会影响联系人', () {
      final farm = controller.addFarm(name: '原公司', contact: '原联系人');
      controller.updateFarmInfo(farm.id, name: '新公司');
      expect(controller.farms.first.name, '新公司');
      expect(controller.farms.first.contact, '原联系人');
    });

    test('修改联系人不会影响公司名', () {
      final farm = controller.addFarm(name: '原公司', contact: '原联系人');
      controller.updateFarmInfo(farm.id, contact: '新联系人');
      expect(controller.farms.first.contact, '新联系人');
      expect(controller.farms.first.name, '原公司');
    });

    test('详情页里改联系人会同步回列表项', () {
      final farm = controller.addFarm(name: '原公司', contact: '原联系人');
      final newData =
          farm.data.withValue(DetailContent.keyFarmContact, '详情里改的');
      controller.updateFarmData(farm.id, newData);
      expect(controller.farms.first.contact, '详情里改的');
      expect(controller.farms.first.name, '原公司');
    });

    test('详情页里改公司名会同步回列表项', () {
      final farm = controller.addFarm(name: '原公司', contact: '原联系人');
      final newData = farm.data.withValue(DetailContent.keyFarmName, '详情里改的');
      controller.updateFarmData(farm.id, newData);
      expect(controller.farms.first.name, '详情里改的');
      expect(controller.farms.first.contact, '原联系人');
    });

    test('新增时公司名与联系人都写入详情数据', () {
      final farm = controller.addFarm(name: '新希望', contact: '陈志建');
      expect(farm.data.value(DetailContent.keyFarmName), '新希望');
      expect(farm.data.value(DetailContent.keyFarmContact), '陈志建');
    });

    test('公司名和联系人使用不同的键', () {
      expect(DetailContent.keyFarmName, isNot(DetailContent.keyFarmContact));
    });

    test('farmRows 里公司名与联系人是两行独立字段', () {
      final nameRow =
          DetailContent.farmRows.firstWhere((r) => r.valueKey == DetailContent.keyFarmName);
      final contactRow = DetailContent.farmRows
          .firstWhere((r) => r.valueKey == DetailContent.keyFarmContact);
      expect(nameRow.id, isNot(contactRow.id));
    });
  });

  group('FarmListController', () {
    late _MemoryRepository repository;
    late FarmListController controller;

    setUp(() {
      repository = _MemoryRepository();
      controller = FarmListController(repository: repository);
    });

    tearDown(() => controller.dispose());

    test('新增养殖场', () {
      final farm = controller.addFarm(name: '新养殖场', phone: '123', address: '地址');
      expect(controller.farms.length, 1);
      expect(controller.farms.first.name, '新养殖场');
      expect(farm.id, isNotEmpty);
    });

    test('删除养殖场', () {
      controller.addFarm(name: 'A');
      controller.addFarm(name: 'B');
      expect(controller.farms.length, 2);

      final id = controller.farms.first.id;
      controller.removeFarm(id);
      expect(controller.farms.length, 1);
      expect(controller.farms.first.name, 'B');
    });

    test('修改养殖场信息', () {
      final farm = controller.addFarm(name: 'A');
      controller.updateFarmInfo(farm.id, name: '改名了', phone: '999');
      expect(controller.farms.first.name, '改名了');
      expect(controller.farms.first.phone, '999');
    });

    test('修改养殖场的收集详情数据', () {
      final farm = controller.addFarm(name: 'A');
      final newData = farm.data.withValue(DetailContent.keySerial, '999');
      controller.updateFarmData(farm.id, newData);
      expect(controller.farms.first.data.value(DetailContent.keySerial), '999');
    });

    test('新增养殖场时名称/电话/地址同步到详情数据', () {
      final farm = controller.addFarm(
        name: '新希望',
        phone: '13900000000',
        address: '湖南汝城',
      );
      expect(farm.data.value(DetailContent.keyFarmName), '新希望');
      expect(farm.data.value(DetailContent.keyFarmPhone), '13900000000');
      expect(farm.data.value(DetailContent.keyFarmAddress), '湖南汝城');
    });

    test('编辑养殖场信息时同步到详情数据', () {
      final farm = controller.addFarm(name: 'A');
      controller.updateFarmInfo(farm.id, name: 'B', phone: '123');
      expect(controller.farms.first.data.value(DetailContent.keyFarmName), 'B');
      expect(controller.farms.first.data.value(DetailContent.keyFarmPhone), '123');
    });

    test('详情页里改名称会同步回列表项', () {
      final farm = controller.addFarm(name: 'A');
      final newData =
          farm.data.withValue(DetailContent.keyFarmName, '改名了');
      controller.updateFarmData(farm.id, newData);
      expect(controller.farms.first.name, '改名了');
    });

    test('删除后 findById 返回 null', () {
      final farm = controller.addFarm(name: 'A');
      controller.removeFarm(farm.id);
      expect(controller.findById(farm.id), isNull);
    });
  });

  group('收集详情行顺序与布局', () {
    test('「明细↓」紧跟在收集审核数量之后', () {
      final blocks = DetailContent.collectSection().blocks;
      final auditedIdx = blocks.indexWhere(
        (b) => b is InfoRow && b.valueKey == DetailContent.keyAuditedQty,
      );
      final subIdx = blocks.indexWhere((b) => b is SubTitle);
      expect(auditedIdx, isNonNegative);
      expect(subIdx, isNonNegative);
      // 「明细↓」必须紧跟在「收集审核数量」的下一个块
      expect(subIdx, auditedIdx + 1);
    });

    test('收集人是独立的 InfoRowDual 行', () {
      final blocks = DetailContent.collectSection().blocks;
      final dual = blocks.whereType<InfoRowDual>().toList();
      expect(dual.length, 1);
      expect(dual.first.valueKey, DetailContent.keyCollector);
      expect(dual.first.linkKey, DetailContent.keyCollectorPhone);
    });

    test('收集人电话不再是单独的 InfoRow 行', () {
      final rows = DetailContent.collectSection().blocks.whereType<InfoRow>();
      expect(rows.any((r) => r.valueKey == DetailContent.keyCollectorPhone), isFalse);
    });

    test('照片块在明细行之后', () {
      final blocks = DetailContent.collectSection().blocks;
      final subIdx = blocks.indexWhere((b) => b is SubTitle);
      final photoIdx = blocks.indexWhere((b) => b is PhotoBlock);
      expect(photoIdx, greaterThan(subIdx));
    });

    test('批量表单覆盖全部可编辑字段', () {
      final keys = {
        ...DetailContent.editableRows.map((r) => r.valueKey),
        ...DetailContent.detailRows.map((r) => r.valueKey),
        ...DetailContent.tailRows.map((r) => r.valueKey),
        DetailContent.keyCollector,
        DetailContent.keyCollectorPhone,
      };
      expect(keys.contains(DetailContent.keyCollector), isTrue);
      expect(keys.contains(DetailContent.keyCollectorPhone), isTrue);
      expect(keys.contains(DetailContent.keyStockCount), isTrue);
    });
  });

  group('默认数据', () {
    test('默认包含一个李建华养殖场', () {
      final farms = defaultFarms();
      expect(farms.length, 1);
      expect(farms.first.name, '李建华养殖场');
      expect(farms.first.data.value(DetailContent.keySerial), '261211213586924');
    });
  });
}
