import 'dart:convert';
import 'dart:typed_data';

import '../models/detail_content.dart';
import '../models/detail_data.dart';
import '../models/farm.dart';
import 'detail_repository.dart';

/// 占位实现：仅在不支持的平台编译时使用。
class StubDetailRepository implements DetailRepository {
  @override
  Future<List<Farm>> loadFarms() async => defaultFarms();

  @override
  Future<void> saveFarms(List<Farm> farms) async {}

  @override
  String exportFarms(List<Farm> farms) => const JsonEncoder().convert(
        {'farms': farms.map((f) => f.toMap()).toList()},
      );

  @override
  List<Farm>? importFarms(String text) => null;

  @override
  Future<String?> importPhoto(String sourcePath) async => null;

  @override
  Future<String?> saveSignature(Uint8List bytes) async => null;

  @override
  Future<void> deletePhoto(String path) async {}
}

DetailRepository createRepository() => StubDetailRepository();
