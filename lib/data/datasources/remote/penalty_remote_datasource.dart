import '../../../core/constants/api_constants.dart';
import '../../models/penalty_model.dart';
import 'dio_client.dart';

class PenaltyRemoteDataSource {
  final DioClient _client;

  PenaltyRemoteDataSource(this._client);

  Future<List<PenaltyModel>> getByPreschoolId(String preschoolId) async {
    final response = await _client.dio.get(
      ApiConstants.penaltiesTable,
      queryParameters: {
        'preschool_id': 'eq.$preschoolId',
        'order': 'penalty_date.desc',
      },
    );
    return (response.data as List)
        .map((e) => PenaltyModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<PenaltyModel>> getLatest({
    int limit = 20,
    int offset = 0,
    String city = '',
    List<String> districts = const [],
    List<int> years = const [],
  }) async {
    final hasRegionFilter = city.isNotEmpty || districts.isNotEmpty;

    final params = <String, dynamic>{
      // 有地區篩選時用 !inner 強制內連接，才能真正過濾掉不符合縣市的資料
      'select': hasRegionFilter
          ? '*,preschools!inner(id,name,city,area)'
          : '*,preschools(id,name,city,area)',
      'order': 'penalty_date.desc',
      'limit': limit,
      'offset': offset,
    };

    // 縣市篩選（PostgREST 嵌入資源篩選）
    if (city.isNotEmpty) {
      params['preschools.city'] = 'eq.$city';
    }
    // 行政區篩選
    if (districts.isNotEmpty) {
      params['preschools.area'] = districts.length == 1
          ? 'eq.${districts.first}'
          : 'in.(${districts.join(',')})';
    }

    // 年份篩選：精確匹配各選中年份，多年份用 PostgREST or+and 組合
    if (years.isNotEmpty) {
      if (years.length == 1) {
        final y = years.first;
        params['penalty_date'] = ['gte.$y-01-01', 'lte.$y-12-31'];
      } else {
        // or=(and(penalty_date.gte.2024-01-01,penalty_date.lte.2024-12-31),and(...))
        final conditions = years
            .map((y) => 'and(penalty_date.gte.$y-01-01,penalty_date.lte.$y-12-31)')
            .join(',');
        params['or'] = '($conditions)';
      }
    }

    final response = await _client.dio.get(
      ApiConstants.penaltiesTable,
      queryParameters: params,
    );
    return (response.data as List)
        .map((e) => PenaltyModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
