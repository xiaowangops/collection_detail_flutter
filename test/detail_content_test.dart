import 'package:collection_detail/models/detail_content.dart';
import 'package:collection_detail/models/detail_data.dart';
import 'package:collection_detail/models/detail_models.dart';
import 'package:collection_detail/widgets/edit_dialogs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('默认数据', () {
    test('包含截图中的关键字段', () {
      final data = DetailContent.defaultData();
      expect(data.value(DetailContent.keyFarmName), '李建华养殖场');
      expect(data.value(DetailContent.keyFarmPhone), '18129351419');
      expect(data.value(DetailContent.keySerial), '261211213586924');
      expect(data.value(DetailContent.keyOrderNo), 'L08S2021977');
      expect(data.value(DetailContent.keyDeathCause), '因病死亡');
      expect(data.value(DetailContent.keyCollector), '祝文平');
      expect(data.value(DetailContent.keyAuditStatus), '审核通过');
      expect(data.value(DetailContent.keyAuditor), '欧军华');
    });

    test('保证是两个分开的标签：保 / 证', () {
      final data = DetailContent.defaultData();
      expect(data.value(DetailContent.keyTagGuarantee), '保');
      expect(data.value(DetailContent.keyTagGuaranteeSecond), '证');
      expect(data.value(DetailContent.keyTagReportCount), '报12');
      expect(data.value(DetailContent.keyTagReceiveCount), '收12');
    });

    test('照片数量与括号计数一致', () {
      final data = DetailContent.defaultData();
      expect(data.photoList(DetailContent.keyPhotoOther).length, 2);
      expect(data.photoList(DetailContent.keyPhotoSmall).length, 0);
      expect(data.photoList(DetailContent.keyPhotoLarge).length, 0);
    });
  });

  group('DetailData', () {
    test('withValue 只更新指定键', () {
      final data = DetailContent.defaultData();
      final updated = data.withValue(DetailContent.keyCollector, '张三');
      expect(updated.value(DetailContent.keyCollector), '张三');
      expect(data.value(DetailContent.keyCollector), '祝文平');
      expect(updated.values.length, data.values.length);
    });

    test('withPhotos 覆盖照片列表', () {
      final data = DetailContent.defaultData();
      final updated =
          data.withPhotos(DetailContent.keyPhotoOther, ['x.jpg']);
      expect(updated.photoList(DetailContent.keyPhotoOther), ['x.jpg']);
      expect(data.photoList(DetailContent.keyPhotoOther).length, 2);
    });

    test('JSON 往返内容一致', () {
      final original = DetailContent.defaultData();
      final restored = DetailData.fromJson(original.toJson());
      expect(restored.values, original.values);
      expect(restored.photos, original.photos);
    });

    test('中文与特殊字符正确转义', () {
      final data = DetailData(
        values: {'a': '引号" 反斜杠\\ 换行\n 制表\t'},
      );
      final restored = DetailData.fromJson(data.toJson());
      expect(restored.value('a'), '引号" 反斜杠\\ 换行\n 制表\t');
    });
  });

  group('页面结构', () {
    test('两个分组且收集详情默认展开', () {
      final sections = DetailContent.sections();
      expect(sections.length, 2);
      expect(sections[0].title, '养殖场户报收详情');
      expect(sections[1].title, '收集详情');
      expect(sections[1].expandedByDefault, isTrue);
      expect(sections[0].expandedByDefault, isFalse);
    });

    test('收集详情包含全部截图行', () {
      final blocks = DetailContent.collectSection().blocks;
      final labels =
          blocks.whereType<InfoRow>().map((r) => r.label).toList();
      expect(labels, contains('流水号：'));
      expect(labels, contains('死因确认：'));
      expect(labels, contains('实时存量量：'));
      expect(labels, contains('收集地与养殖户相距：'));
      expect(labels, contains('审核状态：'));
      expect(labels, contains('审核设备ID：'));
      expect(blocks.whereType<SubTitle>(), isNotEmpty);
      expect(blocks.whereType<NoticeText>(), isNotEmpty);
      expect(blocks.whereType<PhotoBlock>(), isNotEmpty);
      expect(blocks.whereType<SignatureBlock>(), isNotEmpty);
    });

    test('批量表单覆盖所有可编辑字段', () {
      final rows = [
        ...DetailContent.farmRows,
        ...DetailContent.editableRows,
        ...DetailContent.auditRows,
      ];
      expect(rows, isNotEmpty);
      for (final row in rows) {
        expect(row.valueKey, isNotEmpty);
      }
    });
  });

  group('日期时间解析', () {
    test('解析标准格式', () {
      final parts = parseDateTime('2026-12-11 12:17:42');
      expect(parts.year, 2026);
      expect(parts.month, 12);
      expect(parts.day, 11);
      expect(parts.hour, 12);
      expect(parts.minute, 17);
      expect(parts.second, 42);
    });

    test('解析不带秒的格式', () {
      final parts = parseDateTime('2026-01-02 03:04');
      expect(parts.year, 2026);
      expect(parts.month, 1);
      expect(parts.day, 2);
      expect(parts.hour, 3);
      expect(parts.minute, 4);
      expect(parts.second, 0);
    });

    test('空字符串或非法输入不抛异常', () {
      expect(parseDateTime('').year, DateTime.now().year);
      expect(parseDateTime('不是日期').year, DateTime.now().year);
    });
  });
}
