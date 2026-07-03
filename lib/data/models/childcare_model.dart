import '../../domain/entities/childcare.dart';
import 'preschool_model.dart';

class ChildcareModel extends Childcare {
  const ChildcareModel({
    required super.id,
    required super.code,
    required super.name,
    required super.city,
    required super.district,
    required super.address,
    super.phone,
    super.type,
    super.principal,
    super.totalCapacity,
    super.currentCapacity,
    super.vacancy,
    super.evaluationResult,
    super.isQuasiPublic,
    super.hasPenalty,
    super.penaltyCount,
    super.status,
    super.latitude,
    super.longitude,
  });

  factory ChildcareModel.fromJson(Map<String, dynamic> json) {
    // geography 解析共用 PreschoolModel.parseLocation（EWKB hex 等格式）
    final (lat, lng) = PreschoolModel.parseLocation(json['location']);

    return ChildcareModel(
      id: json['id'] as String,
      code: json['code'] as String? ?? '',
      name: json['name'] as String,
      city: json['city'] as String? ?? '',
      district: json['area'] as String? ?? '',
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String?,
      type: json['type'] as String?,
      principal: json['principal'] as String?,
      totalCapacity: json['total_capacity'] as int? ?? 0,
      currentCapacity: json['current_capacity'] as int? ?? 0,
      vacancy: json['vacancy'] as int? ?? 0,
      evaluationResult: json['evaluation_result'] as String?,
      isQuasiPublic: json['is_quasi_public'] as bool? ?? false,
      hasPenalty: json['has_penalty'] as bool? ?? false,
      penaltyCount: json['penalty_count'] as int? ?? 0,
      status: json['status'] as String? ?? 'active',
      latitude: lat,
      longitude: lng,
    );
  }
}
