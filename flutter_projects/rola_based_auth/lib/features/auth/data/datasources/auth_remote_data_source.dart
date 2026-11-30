import 'package:dio/dio.dart';
import 'package:rola_based_auth/core/errors/api_exception.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSource(this.dio);

  Future<AuthResponseModel> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? adminKey,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.register,
        data: {
          'name': name,
          'email': email,
          'password': password,
          'role': role,
          'adminKey': role == 'admin' ? 'admin' : '',
        },
      );

      return AuthResponseModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      );

      return AuthResponseModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<UserModel> getCurrentUser() async {
    try {
      final response = await dio.get(ApiConstants.me);

      return UserModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
