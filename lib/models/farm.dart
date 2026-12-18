import 'detail_data.dart';

/// 一个养殖场（对应一份「收集详情」）
class Farm {
  const Farm({
    required this.id,
    required this.name,
    this.contact = '',
    required this.phone,
    required this.address,
    this.reportCount = '',
    this.receiveCount = '',
    this.data = const DetailData(),
  });

  final String id;

  /// 公司 / 养殖场名称
  final String name;

  /// 联系人（与 [name] 是两个独立字段）
  final String contact;

  final String phone;
  final String address;

  /// 报数（如「报12」中的 12）
  final String reportCount;

  /// 收数（如「收12」中的 12）
  final String receiveCount;

  /// 该养殖场对应的收集详情数据
  final DetailData data;

  Farm copyWith({
    String? name,
    String? contact,
    String? phone,
    String? address,
    String? reportCount,
    String? receiveCount,
    DetailData? data,
  }) {
    return Farm(
      id: id,
      name: name ?? this.name,
      contact: contact ?? this.contact,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      reportCount: reportCount ?? this.reportCount,
      receiveCount: receiveCount ?? this.receiveCount,
      data: data ?? this.data,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'contact': contact,
        'phone': phone,
        'address': address,
        'reportCount': reportCount,
        'receiveCount': receiveCount,
        'data': data.toJson(),
      };

  factory Farm.fromMap(Map<String, dynamic> map) {
    final rawData = map['data'];
    return Farm(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      contact: (map['contact'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      reportCount: (map['reportCount'] ?? '').toString(),
      receiveCount: (map['receiveCount'] ?? '').toString(),
      data: rawData is String
          ? DetailData.fromJson(rawData)
          : const DetailData(),
    );
  }
}
