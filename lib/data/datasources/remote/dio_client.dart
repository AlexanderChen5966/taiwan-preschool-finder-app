import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';

class DioClient {
  late final Dio dio;

  DioClient() {
    dio = Dio(BaseOptions(
      baseUrl: ApiConstants.restBaseUrl,
      headers: {
        'apikey': ApiConstants.supabaseAnonKey,
        'Authorization': 'Bearer ${ApiConstants.supabaseAnonKey}',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Prefer': 'return=representation',
      },
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ));

    dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: false,
      error: true,
    ));
  }
}
