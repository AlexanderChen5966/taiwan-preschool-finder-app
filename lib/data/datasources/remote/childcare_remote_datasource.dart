import '../../../core/constants/api_constants.dart';
import '../../models/childcare_model.dart';
import '../../models/childcare_penalty_model.dart';
import 'dio_client.dart';

class ChildcareRemoteDataSource {
  final DioClient _client;

  ChildcareRemoteDataSource(this._client);

  static const String _select =
      'id,code,name,city,area,address,phone,type,principal,total_capacity,'
      'current_capacity,vacancy,evaluation_result,is_quasi_public,'
      'has_penalty,penalty_count,status,location';

  Future<List<ChildcareModel>> search({
    String? keyword,
    String? city,
    String? district,
    List<String> types = const [],
    bool? hasVacancy,
    List<String> evaluations = const [],
    bool? quasiPublicOnly,
    int page = 0,
    int pageSize = 20,
  }) async {
    final params = <String, dynamic>{
      'select': _select,
      'order': 'vacancy.desc,name',
      'limit': pageSize,
      'offset': page * pageSize,
      'status': 'eq.active',
    };

    if (keyword != null && keyword.isNotEmpty) {
      params['name'] = 'ilike.*$keyword*';
    }
    if (city != null && city.isNotEmpty) {
      params['city'] = 'eq.$city';
    }
    if (district != null && district.isNotEmpty) {
      params['area'] = 'eq.$district';
    }
    if (types.length == 1) {
      params['type'] = 'eq.${types.first}';
    } else if (types.length > 1) {
      params['type'] = 'in.(${types.join(',')})';
    }
    if (hasVacancy == true) {
      params['vacancy'] = 'gt.0';
    }
    if (evaluations.length == 1) {
      params['evaluation_result'] = 'eq.${evaluations.first}';
    } else if (evaluations.length > 1) {
      params['evaluation_result'] = 'in.(${evaluations.join(',')})';
    }
    if (quasiPublicOnly == true) {
      params['is_quasi_public'] = 'eq.true';
    }

    final response = await _client.dio.get(
      ApiConstants.childcareTable,
      queryParameters: params,
    );
    return (response.data as List)
        .map((e) => ChildcareModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ChildcareModel?> getById(String id) async {
    final response = await _client.dio.get(
      ApiConstants.childcareTable,
      queryParameters: {
        'id': 'eq.$id',
        'select': _select,
        'limit': 1,
      },
    );
    final list = response.data as List;
    if (list.isEmpty) return null;
    return ChildcareModel.fromJson(list.first as Map<String, dynamic>);
  }

  Future<List<ChildcareModel>> getAllForMap() async {
    final response = await _client.dio.get(
      ApiConstants.childcareTable,
      queryParameters: {
        'select': 'id,name,city,area,address,type,vacancy,total_capacity,'
            'current_capacity,evaluation_result,is_quasi_public,'
            'has_penalty,penalty_count,location',
        'location': 'not.is.null',
        'status': 'eq.active',
        'limit': 2500,
      },
    );
    return (response.data as List)
        .map((e) => ChildcareModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static const String _penaltySelect =
      '*,childcare_centers(id,name,city,area)';

  /// 最新裁罰 feed（含未比對到名冊的裁罰；嵌入中心摘要）
  Future<List<ChildcarePenaltyModel>> getLatestPenalties({
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await _client.dio.get(
      ApiConstants.childcarePenaltiesTable,
      queryParameters: {
        'select': _penaltySelect,
        'order': 'penalty_date.desc',
        'limit': limit,
        'offset': offset,
      },
    );
    return (response.data as List)
        .map((e) => ChildcarePenaltyModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// 指定中心的裁罰紀錄（詳情頁用）
  Future<List<ChildcarePenaltyModel>> getPenaltiesByCenterId(String id) async {
    final response = await _client.dio.get(
      ApiConstants.childcarePenaltiesTable,
      queryParameters: {
        'childcare_id': 'eq.$id',
        'select': _penaltySelect,
        'order': 'penalty_date.desc',
      },
    );
    return (response.data as List)
        .map((e) => ChildcarePenaltyModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
