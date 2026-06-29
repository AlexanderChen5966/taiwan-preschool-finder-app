import '../../../core/constants/api_constants.dart';
import '../../models/fee_model.dart';
import 'dio_client.dart';

class FeeRemoteDataSource {
  final DioClient _client;

  FeeRemoteDataSource(this._client);

  Future<List<FeeModel>> getByPreschoolId(String preschoolId) async {
    final response = await _client.dio.get(
      ApiConstants.feesTable,
      queryParameters: {
        'preschool_id': 'eq.$preschoolId',
        'order': 'school_year.desc,age_group.asc,fee_item.asc',
      },
    );
    return (response.data as List)
        .map((e) => FeeModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
