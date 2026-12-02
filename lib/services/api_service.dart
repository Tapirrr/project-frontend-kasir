import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'storage_service.dart';

class ApiResponse {
  final bool isSuccess;
  final int statusCode;
  final dynamic data;
  final String message;

  ApiResponse({
    required this.isSuccess,
    required this.statusCode,
    this.data,
    required this.message,
  });
}

class ApiService {
  static Future<Map<String, String>> _getHeaders({bool isJson = true}) async {
    final headers = <String, String>{};
    if (isJson) {
      headers['Content-Type'] = 'application/json';
      headers['Accept'] = 'application/json';
    }

    final token = await StorageService.getToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  static ApiResponse _handleResponse(http.Response res) {
    try {
      final dynamic body = jsonDecode(res.body);
      final isSuccess = res.statusCode >= 200 && res.statusCode < 300;
      String message = '';

      if (body is Map<String, dynamic>) {
        message = body['message']?.toString() ??
            body['error']?.toString() ??
            (isSuccess ? 'Operasi berhasil' : 'Terjadi kesalahan');
      } else {
        message = isSuccess ? 'Operasi berhasil' : 'Terjadi kesalahan (${res.statusCode})';
      }

      return ApiResponse(
        isSuccess: isSuccess,
        statusCode: res.statusCode,
        data: body,
        message: message,
      );
    } catch (_) {
      final isSuccess = res.statusCode >= 200 && res.statusCode < 300;
      return ApiResponse(
        isSuccess: isSuccess,
        statusCode: res.statusCode,
        data: null,
        message: isSuccess ? 'Operasi berhasil' : 'Respon tidak valid (${res.statusCode})',
      );
    }
  }

  static Future<ApiResponse> get(String url, {Map<String, String>? queryParams}) async {
    try {
      Uri uri = Uri.parse(url);
      if (queryParams != null && queryParams.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final headers = await _getHeaders();
      final res = await http.get(uri, headers: headers);
      return _handleResponse(res);
    } catch (e) {
      return ApiResponse(
        isSuccess: false,
        statusCode: 0,
        message: 'Gagal terhubung ke server: ${e.toString()}',
      );
    }
  }

  static Future<ApiResponse> post(String url, dynamic body) async {
    try {
      final headers = await _getHeaders();
      final res = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );
      return _handleResponse(res);
    } catch (e) {
      return ApiResponse(
        isSuccess: false,
        statusCode: 0,
        message: 'Gagal terhubung ke server: ${e.toString()}',
      );
    }
  }

  static Future<ApiResponse> put(String url, dynamic body) async {
    try {
      final headers = await _getHeaders();
      final res = await http.put(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );
      return _handleResponse(res);
    } catch (e) {
      return ApiResponse(
        isSuccess: false,
        statusCode: 0,
        message: 'Gagal terhubung ke server: ${e.toString()}',
      );
    }
  }

  static Future<ApiResponse> patch(String url, dynamic body) async {
    try {
      final headers = await _getHeaders();
      final res = await http.patch(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );
      return _handleResponse(res);
    } catch (e) {
      return ApiResponse(
        isSuccess: false,
        statusCode: 0,
        message: 'Gagal terhubung ke server: ${e.toString()}',
      );
    }
  }

  static Future<ApiResponse> delete(String url) async {
    try {
      final headers = await _getHeaders();
      final res = await http.delete(Uri.parse(url), headers: headers);
      return _handleResponse(res);
    } catch (e) {
      return ApiResponse(
        isSuccess: false,
        statusCode: 0,
        message: 'Gagal terhubung ke server: ${e.toString()}',
      );
    }
  }

  // Multipart request for image upload (POST or PUT)
  static Future<ApiResponse> uploadMultipart({
    required String url,
    required String method,
    required Map<String, String> fields,
    XFile? imageFile,
    String fileFieldName = 'image',
  }) async {
    try {
      final uri = Uri.parse(url);
      final request = http.MultipartRequest(method.toUpperCase(), uri);

      final token = await StorageService.getToken();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // Add text fields
      fields.forEach((key, value) {
        request.fields[key] = value;
      });

      // Add image file if provided
      if (imageFile != null) {
        final bytes = await imageFile.readAsBytes();
        final ext = imageFile.name.split('.').last.toLowerCase();
        final mimeType = ext == 'png' ? 'image/png' : 'image/jpeg';

        final multipartFile = http.MultipartFile.fromBytes(
          fileFieldName,
          bytes,
          filename: imageFile.name,
          contentType: MediaType.parse(mimeType),
        );
        request.files.add(multipartFile);
      }

      final streamedRes = await request.send();
      final res = await http.Response.fromStream(streamedRes);
      return _handleResponse(res);
    } catch (e) {
      return ApiResponse(
        isSuccess: false,
        statusCode: 0,
        message: 'Gagal mengunggah data/gambar: ${e.toString()}',
      );
    }
  }
}
