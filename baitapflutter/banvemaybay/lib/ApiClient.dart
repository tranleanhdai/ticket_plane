import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: "http://10.145.122.15:4444/api",
      connectTimeout: const Duration(seconds: 150),
      receiveTimeout: const Duration(seconds: 150),
      headers: {
        "Content-Type": "application/json",
      },
    ),
  );

  static void setupInterceptors() {
    dio.interceptors.add(
      InterceptorsWrapper(
        // 🟢 Gắn token vào mỗi request
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString("token");
          final refreshToken = prefs.getString("refreshToken");

          if (token != null) {
            options.headers["Authorization"] = "Bearer $token";
          }
          if (refreshToken != null) {
            options.headers["x-refresh-token"] = refreshToken;
          }

          return handler.next(options);
        },

        // 🟢 Khi response trả về
        onResponse: (response, handler) async {
          final prefs = await SharedPreferences.getInstance();

          // Nếu server gửi token mới trong header
          final newAccessToken = response.headers.value("x-access-token");
          if (newAccessToken != null && newAccessToken.isNotEmpty) {
            await prefs.setString("token", newAccessToken);
            print("🔁 Access token refreshed successfully!");
          }

          return handler.next(response);
        },

        // 🔴 Khi có lỗi (như 401)
        onError: (DioException error, handler) async {
          // Nếu lỗi là 401 thì xóa token và điều hướng logout (tuỳ app)
          if (error.response?.statusCode == 401) {
            print("🚫 Unauthorized! Token có thể đã hết hạn hoặc bị revoke.");
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove("token");
            await prefs.remove("refreshToken");

            // 👉 Có thể emit sự kiện logout hoặc điều hướng login lại ở đây
            // ví dụ nếu mày đang dùng Navigator thì:
            // Navigator.of(context).pushReplacementNamed('/login');
          }

          return handler.next(error);
        },
      ),
    );
  }
}
