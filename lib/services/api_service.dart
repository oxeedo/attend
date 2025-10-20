import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://att-api.agropaddi.ng/';
  static const String _tokenKey = 'auth_token';

  // Get stored token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Save token
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Remove token
  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // Get headers with authorization
  static Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    final headers = {
      'Content-Type': 'application/json',
    };
    
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return headers;
  }

  // Generic HTTP request method
  static Future<ApiResponse> makeRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint').replace(
        queryParameters: queryParams,
      );
      
      print('📡 Making $method request to: $uri');
      if (body != null) print('📦 Request body: $body');
      
      final headers = await getHeaders();
      late http.Response response;

      switch (method.toUpperCase()) {
        case 'GET':
          response = await http.get(uri, headers: headers);
          break;
        case 'POST':
          response = await http.post(
            uri,
            headers: headers,
            body: body != null ? json.encode(body) : null,
          );
          break;
        case 'PUT':
          response = await http.put(
            uri,
            headers: headers,
            body: body != null ? json.encode(body) : null,
          );
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: headers);
          break;
        case 'PATCH':
          response = await http.patch(
            uri,
            headers: headers,
            body: body != null ? json.encode(body) : null,
          );
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      print('📨 Response status: ${response.statusCode}');
      print('📨 Response body: ${response.body}');
      
      dynamic responseData;
      try {
        responseData = json.decode(response.body);
      } catch (e) {
        print('⚠️ JSON decode error: $e');
        responseData = {'message': 'Invalid JSON response', 'error': response.body};
      }
      
      final success = response.statusCode >= 200 && response.statusCode < 300;
      print('📈 Request ${success ? 'successful' : 'failed'}: $success');
      
      return ApiResponse(
        success: success,
        statusCode: response.statusCode,
        data: responseData,
        message: responseData is Map ? (responseData['message'] ?? '') : '',
      );
    } catch (e, st) {
      print('❌ Network error: $e');
      print('❌ Stack trace: $st');
      return ApiResponse(
        success: false,
        statusCode: 0,
        data: null,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // GET request
  static Future<ApiResponse> get(
    String endpoint, {
    Map<String, String>? queryParams,
  }) {
    return makeRequest('GET', endpoint, queryParams: queryParams);
  }

  // POST request
  static Future<ApiResponse> post(
    String endpoint, {
    Map<String, dynamic>? body,
  }) {
    return makeRequest('POST', endpoint, body: body);
  }

  // PUT request
  static Future<ApiResponse> put(
    String endpoint, {
    Map<String, dynamic>? body,
  }) {
    return makeRequest('PUT', endpoint, body: body);
  }

  // DELETE request
  static Future<ApiResponse> delete(String endpoint) {
    return makeRequest('DELETE', endpoint);
  }

  // PATCH request
  static Future<ApiResponse> patch(
    String endpoint, {
    Map<String, dynamic>? body,
  }) {
    return makeRequest('PATCH', endpoint, body: body);
  }
}

class ApiResponse {
  final bool success;
  final int statusCode;
  final dynamic data;
  final String message;

  ApiResponse({
    required this.success,
    required this.statusCode,
    required this.data,
    required this.message,
  });

  bool get isSuccess => success && statusCode >= 200 && statusCode < 300;
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isServerError => statusCode >= 500;
}
