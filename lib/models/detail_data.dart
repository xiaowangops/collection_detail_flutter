import 'dart:convert';

/// 页面全部可编辑内容。
/// 只保存「键 -> 值」，界面结构由 DetailContent 描述，两者解耦。
class DetailData {
  const DetailData({
    this.values = const {},
    this.photos = const {},
  });

  final Map<String, String> values;
  final Map<String, List<String>> photos;

  String value(String key) => values[key] ?? '';

  List<String> photoList(String key) => photos[key] ?? const [];

  DetailData withValue(String key, String value) => DetailData(
        values: {...values, key: value},
        photos: photos,
      );

  DetailData withPhotos(String key, List<String> list) => DetailData(
        values: values,
        photos: {...photos, key: list},
      );

  String toJson() => jsonEncode({
        'values': values,
        'photos': photos,
      });

  factory DetailData.fromJson(String text) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map) return const DetailData();
      final rawValues = decoded['values'];
      final rawPhotos = decoded['photos'];
      final Map<String, String> values = {};
      if (rawValues is Map) {
        rawValues.forEach((key, value) {
          if (value != null) values[key.toString()] = value.toString();
        });
      }
      final Map<String, List<String>> photos = {};
      if (rawPhotos is Map) {
        rawPhotos.forEach((key, value) {
          if (value is List) {
            photos[key.toString()] = value.map((e) => e.toString()).toList();
          }
        });
      }
      return DetailData(values: values, photos: photos);
    } catch (_) {
      return const DetailData();
    }
  }
}
