import 'dart:convert';
import 'dart:typed_data';
import '../../domain/entities/preschool.dart';

class PreschoolModel extends Preschool {
  const PreschoolModel({
    required super.id,
    required super.code,
    required super.name,
    required super.city,
    required super.district,
    required super.address,
    super.phone,
    super.type,
    super.capacity,
    super.principal,
    super.hasPenalty,
    super.penaltyCount,
    super.latitude,
    super.longitude,
  });

  factory PreschoolModel.fromJson(Map<String, dynamic> json) {
    final (lat, lng) = parseLocation(json['location']);

    return PreschoolModel(
      id: json['id'] as String,
      code: json['code'] as String? ?? '',
      name: json['name'] as String,
      city: json['city'] as String? ?? '',
      district: json['area'] as String? ?? '',
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String?,
      type: json['type'] as String?,
      capacity: json['capacity'] as int?,
      principal: json['principal'] as String?,
      hasPenalty: json['has_penalty'] as bool? ?? false,
      penaltyCount: json['penalty_count'] as int? ?? 0,
      latitude: lat,
      longitude: lng,
    );
  }

  /// 解析 Supabase geography 欄位（GeoJSON 物件/字串、EWKB hex、WKT）為 (lat, lng)。
  /// ChildcareModel 等其他 Model 亦共用此解析。
  static (double?, double?) parseLocation(dynamic loc) {
    double? lat;
    double? lng;

    if (loc != null) {
      if (loc is Map) {
        // GeoJSON 物件：{"type":"Point","coordinates":[lng,lat]}
        final coords = loc['coordinates'];
        if (coords is List && coords.length >= 2) {
          lng = (coords[0] as num).toDouble();
          lat = (coords[1] as num).toDouble();
        }
      } else if (loc is String && loc.isNotEmpty) {
        if (loc.startsWith('{')) {
          // GeoJSON 字串
          try {
            final geo = jsonDecode(loc) as Map<String, dynamic>;
            final coords = geo['coordinates'] as List;
            lng = (coords[0] as num).toDouble();
            lat = (coords[1] as num).toDouble();
          } catch (_) {}
        } else if (RegExp(r'^[0-9A-Fa-f]+$').hasMatch(loc) && loc.length >= 42) {
          // EWKB hex（Supabase geography 預設格式）
          // 格式：01 [type 4B] [SRID 4B 若有] [X 8B] [Y 8B]，小端序
          try {
            final hasSrid = loc.substring(2, 10).toUpperCase() == '01000020' ||
                loc.substring(2, 10).toUpperCase() == '20000001';
            final xOffset = hasSrid ? 18 : 10; // SRID 占 4 bytes = 8 hex
            lng = _ewkbDouble(loc, xOffset);
            lat = _ewkbDouble(loc, xOffset + 16);
          } catch (_) {}
        } else {
          // WKT："SRID=4326;POINT(lng lat)"
          final m = RegExp(r'POINT\(([0-9.\-]+)\s([0-9.\-]+)\)').firstMatch(loc);
          if (m != null) {
            lng = double.tryParse(m.group(1)!);
            lat = double.tryParse(m.group(2)!);
          }
        }
      }
    }

    return (lat, lng);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'city': city,
        'district': district,
        'address': address,
        'phone': phone,
        'type': type,
        'capacity': capacity,
        'has_penalty': hasPenalty,
        'penalty_count': penaltyCount,
        'latitude': latitude,
        'longitude': longitude,
      };

  String toJsonString() => jsonEncode(toJson());

  static PreschoolModel fromJsonString(String s) =>
      PreschoolModel.fromJson(jsonDecode(s) as Map<String, dynamic>);

  // 從 EWKB hex 字串中解析 IEEE 754 double（小端序）
  static double _ewkbDouble(String hex, int hexOffset) {
    final bytes = Uint8List(8);
    for (var i = 0; i < 8; i++) {
      bytes[i] = int.parse(hex.substring(hexOffset + i * 2, hexOffset + i * 2 + 2), radix: 16);
    }
    return ByteData.sublistView(bytes).getFloat64(0, Endian.little);
  }
}
