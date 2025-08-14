import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models/api_response.dart';

class ApiService {
  final http.Client _client = http.Client();
  
  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  
  factory ApiService() {
    return _instance;
  }
  
  ApiService._internal();
  
  // GET request
  Future<ApiResponse<T>> get<T>(
    String url, {
    Map<String, String>? headers,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final response = await _client.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json', ...?headers},
      );
      
      return _processResponse(response, fromJson);
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }
  
  // POST request
  Future<ApiResponse<T>> post<T>(
    String url, {
    Map<String, String>? headers,
    dynamic body,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json', ...?headers},
        body: jsonEncode(body),
      );
      
      return _processResponse(response, fromJson);
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }
  
  // Helper method to process API responses
  ApiResponse<T> _processResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>)? fromJson,
  ) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final jsonData = jsonDecode(response.body);
      
      if (fromJson != null) {
        final data = fromJson(jsonData);
        return ApiResponse.success(data);
      } 
      return ApiResponse.success(jsonData as T);
    } else {
      return ApiResponse.error(
        'Server error: ${response.statusCode} - ${response.body}',
      );
    }
  }
  
  // Additional methods for PUT, DELETE, etc.
}