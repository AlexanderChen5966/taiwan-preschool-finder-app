import '../../../core/constants/api_constants.dart';
import '../../models/preschool_model.dart';
import 'dio_client.dart';

class PreschoolRemoteDataSource {
  final DioClient _client;

  PreschoolRemoteDataSource(this._client);

  static const String _select =
      'id,code,name,city,area,address,phone,type,capacity,principal,has_penalty,penalty_count,location';

  Future<List<PreschoolModel>> search({
    String? keyword,
    String? city,
    String? district,
    List<String> types = const [],
    bool? hasPenalty,
    int page = 0,
    int pageSize = 20,
  }) async {
    final params = <String, dynamic>{
      'select': _select,
      'order': hasPenalty == true ? 'penalty_count.desc,name' : 'name',
      'limit': pageSize,
      'offset': page * pageSize,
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
    if (hasPenalty == true) {
      params['has_penalty'] = 'eq.true';
    }

    final response = await _client.dio.get(
      ApiConstants.preschoolsTable,
      queryParameters: params,
    );
    return (response.data as List)
        .map((e) => PreschoolModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<PreschoolModel?> getById(String id) async {
    final response = await _client.dio.get(
      ApiConstants.preschoolsTable,
      queryParameters: {
        'id': 'eq.$id',
        'select': _select,
        'limit': 1,
      },
    );
    final list = response.data as List;
    if (list.isEmpty) return null;
    return PreschoolModel.fromJson(list.first as Map<String, dynamic>);
  }

  Future<List<PreschoolModel>> getAllForMap() async {
    final response = await _client.dio.get(
      ApiConstants.preschoolsTable,
      queryParameters: {
        'select': 'id,name,city,area,address,type,has_penalty,penalty_count,location',
        'location': 'not.is.null',
        'limit': 2000,
      },
    );
    return (response.data as List)
        .map((e) => PreschoolModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<String>> getCities() async {
    final response = await _client.dio.get('rpc/get_distinct_cities');
    return (response.data as List)
        .map((e) => e['city'] as String)
        .toList();
  }

  Future<List<PreschoolModel>> nearbyPreschools({
    required double lat,
    required double lng,
    double radiusKm = 2,
  }) async {
    final response = await _client.dio.post(
      ApiConstants.nearbyRpc,
      data: {'lat': lat, 'lng': lng, 'radius_km': radiusKm},
    );
    return (response.data as List)
        .map((e) => PreschoolModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
