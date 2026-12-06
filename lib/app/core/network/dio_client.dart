import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';

class DioClient {
  DioClient() {
    dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: {'Accept': 'application/json', 'User-Agent': ApiConstants.userAgent},
    ));
    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(request: false, responseBody: false));
    }
  }

  late final Dio dio;
}
