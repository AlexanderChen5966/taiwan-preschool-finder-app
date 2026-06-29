import '../entities/fee.dart';

abstract class IFeeRepository {
  Future<List<Fee>> getByPreschoolId(String preschoolId);
}
