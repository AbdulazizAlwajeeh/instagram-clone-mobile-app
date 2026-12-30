import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yemengram/core/network/api_constants.dart';
import 'package:yemengram/core/network/auth_interceptor.dart';
import 'package:yemengram/core/storage/token_storage.dart';

class DioClient {
  final Dio _dio;
  final TokenStorage _storage;

  DioClient(TokenStorage storage)
    : _storage = storage,
      _dio = Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: ApiConstants.connectTimeout,
          receiveTimeout: ApiConstants.receiveTimeout,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      ) {
    _dio.interceptors.add(AuthInterceptor(storage));

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true),
      );
    }
  }

  Dio get instance => _dio;

  String? get accessToken => _storage.getAccessToken;
}
