import 'dart:convert';
import 'package:defender/services/auth.dart';
import 'package:http/http.dart' as http;

class ApiResponse<T> {
  final int code;
  final T? data;
  final String? message;
  final Map<String, dynamic>? pageInfo;
  final int? total;

  ApiResponse({
    required this.code,
    this.data,
    this.message,
    this.pageInfo,
    this.total,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return ApiResponse<T>(
      code: json['code'] ?? 0,
      data: json['data'] != null ? fromJsonT(json['data']) : null,
      message: json['message'],
      pageInfo: json['pageInfo'] != null ? Map<String, dynamic>.from(json['pageInfo']) : null,
      total: json['total'],
    );
  }

  factory ApiResponse.listFromJson(
    Map<String, dynamic> json,
    T Function(List<dynamic>) fromJsonT,
  ) {
    return ApiResponse<T>(
      code: json['code'] ?? 0,
      data: json['data'] != null ? fromJsonT(json['data']) : null,
      message: json['message'],
      pageInfo: json['pageInfo'] != null ? Map<String, dynamic>.from(json['pageInfo']) : null,
      total: json['total'],
    );
  }
}

class ApiListResponse<T> {
  final int code;
  final List<T>? data;
  final String? message;
  final Map<String, dynamic>? pageInfo;
  final int? total;

  ApiListResponse({
    required this.code,
    this.data,
    this.message,
    this.pageInfo,
    this.total,
  });

  factory ApiListResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return ApiListResponse<T>(
      code: json['code'] ?? 0,
      data: json['data'] != null
          ? List<T>.from((json['data'] as List).map((item) => fromJsonT(item)))
          : null,
      message: json['message'],
      pageInfo: json['pageInfo'] != null ? Map<String, dynamic>.from(json['pageInfo']) : null,
      total: json['total'],
    );
  }
}

enum ApiAuthType { public, jwt, internal }

class ApiService {
  static const String _url = 'http://localhost:3000/api';
  final String baseUrl;
  final String? defaultApiKey;
  final AuthService auth;
  // final _auth = AuthService();
  Future<String?> Function()? getJwt = null;
  Future<String?> Function()? getApiKey = null;
  ApiService(
      {required this.auth,
      this.baseUrl = _url,
      this.defaultApiKey,
      this.getApiKey = null,
      this.getJwt = null});

  Future<ApiResponse<T>?> request<T>(
    String endpoint, {
    String method = 'GET',
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParams,
    ApiAuthType authType = ApiAuthType.public,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    // Build URI
    Uri uri = _buildUri(endpoint, queryParams);
    final finalHeaders = await _buildHeaders(authType, headers);

    final response = await _sendRequest(method, uri, finalHeaders, body);
    if (response.statusCode == 401) {
      await auth.logoutAndRedirect();
      throw Exception('Unauthorized (401)');
    }

    try {
      final json = jsonDecode(response.body);
      
      // Beautiful JSON logging for API responses
      print('🔍 === RAW API RESPONSE ===');
      print('   - Status Code: ${response.statusCode}');
      print('   - Response Headers: ${response.headers}');
      print('   - Response Body Length: ${response.body.length}');
      print('   📊 Parsed JSON Response:');
      try {
        const encoder = JsonEncoder.withIndent('      ');
        final jsonString = encoder.convert(json);
        print(jsonString);
      } catch (e) {
        print('   ⚠️ Could not format JSON: $e');
        print('   📄 Raw response: ${response.body}');
      }
      
      return ApiResponse<T>.fromJson(json, fromJson);
    } catch (error) {
      print('❌ === API RESPONSE PARSING ERROR ===');
      print('   - Error: $error');
      print('   - Raw response body: ${response.body}');
      print('   - Response status: ${response.statusCode}');
      return null;
    }
  }

  Future<ApiListResponse<T>> requestList<T>(
    String endpoint, {
    String method = 'GET',
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParams,
    ApiAuthType authType = ApiAuthType.public,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    print('🔍 === CHARACTERS LIST API CALL ===');
    print('   - Endpoint: $endpoint');
    print('   - Method: $method');
    print('   - Auth: ${authType.name}');
    
    Uri uri = _buildUri(endpoint, queryParams);
    final finalHeaders = await _buildHeaders(authType, headers);

    final response = await _sendRequest(method, uri, finalHeaders, body);

    print('🔍 === CHARACTERS LIST API RESPONSE ===');
    print('   - Status Code: ${response.statusCode}');
    print('   - Response Headers: ${response.headers}');
    print('   - Response Body Length: ${response.body.length}');

    if (response.statusCode == 401) {
      print('❌ Unauthorized (401) - redirecting to login');
      await auth.logoutAndRedirect();
      throw Exception('Unauthorized (401)');
    }

    try {
      final json = jsonDecode(response.body);
      
      print('   📊 Parsed JSON Response:');
      try {
        const encoder = JsonEncoder.withIndent('      ');
        final jsonString = encoder.convert(json);
        print(jsonString);
      } catch (e) {
        print('   ⚠️ Could not format JSON: $e');
        print('   📄 Raw response: ${response.body}');
      }
      
      final result = ApiListResponse<T>.fromJson(json, fromJson);
      print('   ✅ Characters list parsed successfully');
      print('   - Total characters: ${result.data?.length ?? 0}');
      if (result.data != null) {
        for (int i = 0; i < result.data!.length; i++) {
          final char = result.data![i];
          // Use dynamic access for logging since we don't know the exact type
          if (char is dynamic) {
            try {
              final id = char.id?.toString() ?? 'unknown';
              final type = char.type?.toString() ?? 'unknown';
              final level = char.level?.toString() ?? 'unknown';
              print('   - Character $i: ID=$id, Type=$type, Level=$level');
            } catch (e) {
              print('   - Character $i: [Error accessing properties: $e]');
            }
          } else {
            print('   - Character $i: [Unknown type: ${char.runtimeType}]');
          }
        }
      }
      
      return result;
    } catch (error) {
      print('❌ === CHARACTERS LIST API PARSING ERROR ===');
      print('   - Error: $error');
      print('   - Raw response body: ${response.body}');
      print('   - Response status: ${response.statusCode}');
      rethrow;
    }
  }

  /// Constructs full URI with query params
  Uri _buildUri(String endpoint, Map<String, dynamic>? queryParams) {
    Uri uri = Uri.parse('$baseUrl$endpoint');
    if (queryParams != null && queryParams.isNotEmpty) {
      uri = uri.replace(queryParameters: {
        ...uri.queryParameters,
        ...queryParams.map((k, v) => MapEntry(k, v.toString())),
      });
    }
    return uri;
  }

  /// Builds headers including auth tokens
  Future<Map<String, String>> _buildHeaders(
      ApiAuthType authType, Map<String, String>? headers) async {
    final finalHeaders = <String, String>{
      'Content-Type': 'application/json',
      if (headers != null) ...headers,
    };

    switch (authType) {
      case ApiAuthType.jwt:
        final token = await auth.token;
        if (token == null) {
          await auth.logoutAndRedirect();
          throw Exception('No JWT token found');
        }
        finalHeaders['Authorization'] = 'Bearer $token';
        break;
      case ApiAuthType.internal:
        finalHeaders['x-api-key'] =
            'your-internal-api-key'; // replace with actual logic
        break;
      case ApiAuthType.public:
        break;
    }

    return finalHeaders;
  }

  /// Dispatches the HTTP method
  Future<http.Response> _sendRequest(String method, Uri uri,
      Map<String, String> headers, Map<String, dynamic>? body) {
    switch (method.toUpperCase()) {
      case 'POST':
        return http.post(uri, headers: headers, body: jsonEncode(body));
      case 'PUT':
        return http.put(uri, headers: headers, body: jsonEncode(body));
      case 'DELETE':
        return http.delete(uri, headers: headers);
      case 'GET':
      default:
        return http.get(uri, headers: headers);
    }
  }
}
