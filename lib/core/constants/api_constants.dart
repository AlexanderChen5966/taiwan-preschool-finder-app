import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  static String get restBaseUrl => '$supabaseUrl/rest/v1/';

  static const String preschoolsTable = 'preschools';
  static const String penaltiesTable = 'penalties';
  static const String feesTable = 'fees';
  static const String childcareTable = 'childcare_centers';
  static const String childcarePenaltiesTable = 'childcare_penalties';
  static const String nearbyRpc = 'rpc/nearby_preschools';
  static const String nearbyChildcareRpc = 'rpc/nearby_childcares';

  static const String hivePreschoolBox = 'preschool_cache';
  static const int searchDebounceMs = 300;
  static const int cacheExpiryDays = 7;
}
