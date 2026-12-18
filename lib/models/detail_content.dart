import 'detail_data.dart';
import 'detail_models.dart';

/// 页面内容定义：字段、默认值、页面结构，全部与截图一一对应。
class DetailContent {
  // ---------- 顶部养殖场信息 ----------
  static const String keyFarmName = 'farm_name';
  /// 联系人（与公司/养殖场名称是两个独立字段）
  static const String keyFarmContact = 'farm_contact';
  static const String keyFarmPhone = 'farm_phone';
  static const String keyFarmAddress = 'farm_address';
  static const String keyTagGuarantee = 'tag_guarantee';
  static const String keyTagGuaranteeSecond = 'tag_guarantee_second';
  static const String keyTagReportCount = 'tag_report_count';
  static const String keyTagReceiveCount = 'tag_receive_count';

  // ---------- 收集详情 ----------
  static const String keySerial = 'serial_no';
  static const String keyOrderNo = 'order_no';
  static const String keyDeathCause = 'death_cause';
  static const String keyEarTag = 'ear_tag';
  static const String keyCollectQty = 'collect_qty';
  static const String keyAuditedQty = 'audited_qty';
  static const String keySmallCount = 'small_count';
  static const String keyLargeCount = 'large_count';
  static const String keyStockCount = 'stock_count';
  static const String keyDisinfect = 'disinfect';
  static const String keyColdStore = 'cold_store';
  static const String keyVehicle = 'vehicle';
  static const String keyCollector = 'collector';
  static const String keyCollectorPhone = 'collector_phone';
  static const String keyCollectTime = 'collect_time';
  static const String keyLastModify = 'last_modify';
  static const String keyCoord = 'coord';
  static const String keyFarmDistance = 'farm_distance';
  static const String keyRemark = 'remark';

  // ---------- 死畜照片 ----------
  static const String keyPhotoSmall = 'photo_small';
  static const String keyPhotoLarge = 'photo_large';
  static const String keyPhotoOther = 'photo_other';

  // ---------- 签名 ----------
  static const String keyCollectorSign = 'collector_sign';
  static const String keyAuditSign = 'audit_sign';

  // ---------- 审核 ----------
  static const String keyAuditStatus = 'audit_status';
  static const String keyAuditOpinion = 'audit_opinion';
  static const String keyAuditor = 'auditor';
  static const String keyAuditQty = 'audit_qty';
  static const String keyAuditRemark = 'audit_remark';
  static const String keyAuditTime = 'audit_time';
  static const String keyAuditDevice = 'audit_device';
  static const String keyAuditCoord = 'audit_coord';
  static const String keyAuditColdDistance = 'audit_cold_distance';

  /// 内置占位图（无真实图片时的占位）
  static const String builtinPig1 = 'builtin:pig_1';
  static const String builtinPig2 = 'builtin:pig_2';
  static const String builtinSign = 'builtin:sign';

  static const Map<String, String> defaultValues = {
    keyFarmName: '李建华养殖场',
    keyFarmContact: '李建华',
    keyFarmPhone: '18129351419',
    keyFarmAddress: '濂头乡庙前村濂头乡庙前村大窝猪',
    keyTagGuarantee: '保',
    keyTagGuaranteeSecond: '证',
    keyTagReportCount: '报12',
    keyTagReceiveCount: '收12',
    keySerial: '261211213586924',
    keyOrderNo: 'L08S2021977',
    keyDeathCause: '因病死亡',
    keyEarTag: '(0)个',
    keyCollectQty: '猪12头;',
    keyAuditedQty: '猪12头;',
    keySmallCount: '5头',
    keyLargeCount: '7头',
    keyStockCount: '86',
    keyDisinfect: '碘制剂/5%/喷雾',
    keyColdStore: '汝城县收集中心',
    keyVehicle: '湘LD3267',
    keyCollector: '祝文平',
    keyCollectorPhone: '18973509892',
    keyCollectTime: '2026-12-11 12:17:42',
    keyLastModify: '',
    keyCoord: '113.823781,25.719983',
    keyFarmDistance: '83m',
    keyRemark: '',
    keyAuditStatus: '审核通过',
    keyAuditOpinion: '正常通过',
    keyAuditor: '欧军华',
    keyAuditQty: '猪12头',
    keyAuditRemark: '',
    keyAuditTime: '2026-12-11 15:52:36',
    keyAuditDevice: '',
    keyAuditCoord: '113.511518, 25.455427',
    keyAuditColdDistance: '未知',
    keyCollectorSign: builtinSign,
    keyAuditSign: builtinSign,
  };

  static const Map<String, List<String>> defaultPhotos = {
    keyPhotoSmall: [],
    keyPhotoLarge: [],
    keyPhotoOther: [builtinPig1, builtinPig2],
  };

  static DetailData defaultData() => const DetailData(
        values: defaultValues,
        photos: defaultPhotos,
      );
  /// 养殖场信息字段
  static const List<InfoRow> farmRows = [
    InfoRow(id: 'f_name', label: '养殖场名称', valueKey: keyFarmName),
    InfoRow(id: 'f_contact', label: '联系人', valueKey: keyFarmContact),
    InfoRow(
        id: 'f_phone',
        label: '联系电话',
        valueKey: keyFarmPhone,
        type: ValueType.phone,
        link: true),
    InfoRow(id: 'f_address', label: '养殖场地址', valueKey: keyFarmAddress),
    InfoRow(id: 'f_guarantee', label: '标记一', valueKey: keyTagGuarantee),
    InfoRow(
        id: 'f_guarantee_second',
        label: '标记二',
        valueKey: keyTagGuaranteeSecond),
    InfoRow(id: 'f_report', label: '标记三', valueKey: keyTagReportCount),
    InfoRow(id: 'f_receive', label: '标记四', valueKey: keyTagReceiveCount),
  ];

  /// 收集详情字段（标签带「：」与截图一致）
  static const List<InfoRow> editableRows = [
    InfoRow(id: 'r_serial', label: '流水号：', valueKey: keySerial),
    InfoRow(id: 'r_order', label: '收集单号：', valueKey: keyOrderNo),
    InfoRow(id: 'r_cause', label: '死因确认：', valueKey: keyDeathCause),
    InfoRow(id: 'r_ear', label: '死畜耳标：', valueKey: keyEarTag),
    InfoRow(id: 'r_collect_qty', label: '收集数量：', valueKey: keyCollectQty),
    InfoRow(id: 'r_audited_qty', label: '收集审核数量：', valueKey: keyAuditedQty),
  ];

  /// 「明细↓」之后的字段（照片块之前的明细行）
  static const List<InfoRow> detailRows = [
    InfoRow(id: 'r_small', label: '小于50cm：', valueKey: keySmallCount),
    InfoRow(id: 'r_large', label: '大于50cm （含）：', valueKey: keyLargeCount),
    InfoRow(
        id: 'r_stock',
        label: '实时存量量：',
        valueKey: keyStockCount,
        type: ValueType.number),
    InfoRow(id: 'r_disinfect', label: '消毒情况：', valueKey: keyDisinfect),
    InfoRow(id: 'r_cold', label: '收集冷库：', valueKey: keyColdStore),
    InfoRow(id: 'r_vehicle', label: '收集车辆：', valueKey: keyVehicle),
  ];

  /// 收集人（姓名与电话在同一行，电话靠右并可点击拨号）
  static const InfoRowDual collectorRow = InfoRowDual(
    id: 'r_collector',
    label: '收集人：',
    valueKey: keyCollector,
    linkKey: keyCollectorPhone,
    linkLabel: '收集人电话',
  );

  /// 「明细↓」之后的其余字段（时间、坐标、备注）
  static const List<InfoRow> tailRows = [
    InfoRow(
        id: 'r_collect_time',
        label: '收集时间：',
        valueKey: keyCollectTime,
        type: ValueType.dateTime),
    InfoRow(
        id: 'r_last_modify',
        label: '最后修改时间：',
        valueKey: keyLastModify,
        type: ValueType.dateTime),
    InfoRow(id: 'r_coord', label: '收集地坐标：', valueKey: keyCoord),
    InfoRow(
        id: 'r_farm_distance',
        label: '收集地与养殖户相距：',
        valueKey: keyFarmDistance),
    InfoRow(
        id: 'r_remark',
        label: '备注：',
        valueKey: keyRemark,
        type: ValueType.longText),
  ];

  /// 审核字段
  static const List<InfoRow> auditRows = [
    InfoRow(id: 'a_status', label: '审核状态：', valueKey: keyAuditStatus),
    InfoRow(id: 'a_opinion', label: '审核意见：', valueKey: keyAuditOpinion),
    InfoRow(id: 'a_auditor', label: '审核人：', valueKey: keyAuditor),
    InfoRow(id: 'a_qty', label: '审核数量：', valueKey: keyAuditQty),
    InfoRow(
        id: 'a_remark',
        label: '审核备注：',
        valueKey: keyAuditRemark,
        type: ValueType.longText),
    InfoRow(
        id: 'a_time',
        label: '审核时间：',
        valueKey: keyAuditTime,
        type: ValueType.dateTime),
    InfoRow(id: 'a_device', label: '审核设备ID：', valueKey: keyAuditDevice),
    InfoRow(id: 'a_coord', label: '审核坐标：', valueKey: keyAuditCoord),
    InfoRow(
        id: 'a_cold_distance',
        label: '审核地与冷库相距：',
        valueKey: keyAuditColdDistance),
  ];
  /// 「收集详情」分组的完整结构
  static DetailSection collectSection() => DetailSection(
        id: 'sec_collect',
        title: '收集详情',
        expandedByDefault: true,
        blocks: <Block>[
          ...editableRows,
          const SubTitle('明细↓'),
          ...detailRows,
          collectorRow,
          ...tailRows,
          const PhotoBlock(
            label: '死畜照片：',
            groups: [
              PhotoGroup('小于50cm', keyPhotoSmall),
              PhotoGroup('大于50cm（含）', keyPhotoLarge),
              PhotoGroup('其它', keyPhotoOther),
            ],
          ),
          const NoticeText(
              '监管照片(收集数量大于等于200,死畜收集视频和监管照片必填)：'),
          const SignatureBlock(label: '收集员签名：', valueKey: keyCollectorSign),
          ...auditRows,
          const SignatureBlock(label: '审核签名：', valueKey: keyAuditSign),
        ],
      );

  /// 「养殖场户报收详情」分组
  static DetailSection reportSection() => const DetailSection(
        id: 'sec_report',
        title: '养殖场户报收详情',
        expandedByDefault: false,
        blocks: [
          InfoRow(id: 'rr_name', label: '养殖场名称', valueKey: keyFarmName),
          InfoRow(id: 'rr_contact', label: '联系人', valueKey: keyFarmContact),
          InfoRow(
              id: 'rr_phone',
              label: '联系电话',
              valueKey: keyFarmPhone,
              type: ValueType.phone,
              link: true),
          InfoRow(id: 'rr_address', label: '养殖场地址', valueKey: keyFarmAddress),
          InfoRow(id: 'rr_qty', label: '报收数量', valueKey: keyCollectQty),
        ],
      );

  static List<DetailSection> sections() =>
      <DetailSection>[reportSection(), collectSection()];
}
