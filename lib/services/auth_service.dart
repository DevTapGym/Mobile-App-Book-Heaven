import 'package:dio/dio.dart';

class AuthService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://10.0.2.2:8080/api/v1/auth',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await _dio.post(
        '/login',
        data: {"username": username, "password": password},
      );

      // Kiểm tra status code hoặc message trả về
      if (response.statusCode == 200 && response.data['data'] != null) {
        final data = response.data['data'];

        return {
          'token': data['access_token'],
          'account': data['account'], // chứa id, email, name, role...
        };
      } else {
        throw Exception(response.data['message'] ?? 'Đăng nhập thất bại');
      }
    } on DioException catch (e) {
      // Bắt lỗi từ server
      if (e.response != null && e.response?.data != null) {
        throw Exception(e.response?.data['message'] ?? 'Đăng nhập thất bại');
      }
      // Bắt lỗi kết nối (network)
      throw Exception('Không thể kết nối đến server. Vui lòng thử lại.');
    }
  }
}
