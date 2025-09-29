import 'dart:convert';
import 'package:defender/services/api.dart';
import 'package:defender/storages/models/user.dart';
import 'package:defender/storages/share_prefences.dart';
import 'package:flutter/material.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;

  AuthService._internal() {
    api = ApiService(
      baseUrl: 'http://127.0.0.1:3000/api',
      defaultApiKey: 'MY_API_KEY',
      auth: this,
    );
  }
  
  late final ApiService api;
  GlobalKey<NavigatorState>? navigatorKey;

  // Demo credentials
  static const String demoEmail = 'admin@example.com';
  static const String demoPassword = 'admin123';

  Future<User?> login(String email, String password) async {
    try {
      print('🔐 Attempting login for: $email');
      
      // Try API login first
      final response = await api.request<dynamic>(
        '/auth/login',
        method: 'post',
        body: {'email': email, 'password': password},
        fromJson: (data) => data,
      );

      print('📡 API Response: ${response?.status}');
      print('📡 Response data: ${response?.data}');

      if (response?.status == 200 && response?.data != null) {
        return await _parseAndSaveUser(response!.data, email);
      } else {
        print('❌ Login failed: ${response?.message ?? 'Unknown error'}');
        return null;
      }
    } catch (e) {
      print('❌ Login error: $e');
      // Fallback to demo user for demo purposes only if API fails
      if (email == demoEmail && password == demoPassword) {
        print('🔄 API failed, using demo user fallback');
        return await _createDemoUser(email);
      }
      return null;
    }
  }

  Future<User?> register(String email, String password) async {
    try {
      print('📝 Attempting registration for: $email');
      
      final response = await api.request<dynamic>(
        '/auth/register',
        method: 'post',
        body: {'email': email, 'password': password},
        fromJson: (data) => data,
      );

      print('📡 Registration Response: ${response?.status}');
      print('📡 Response data: ${response?.data}');

      if (response?.status == 200 && response?.data != null) {
        return await _parseAndSaveUser(response!.data, email);
      } else {
        print('❌ Registration failed: ${response?.message ?? 'Unknown error'}');
        return null;
      }
    } catch (e) {
      print('❌ Registration error: $e');
      return null;
    }
  }

  Future<User?> _parseAndSaveUser(dynamic responseData, String email) async {
    try {
      print('🔍 Parsing user data from API response');
      print('Response data type: ${responseData.runtimeType}');
      print('Response data: $responseData');

      Map<String, dynamic> userData;
      
      // Handle different response formats
      if (responseData is String) {
        userData = jsonDecode(responseData);
      } else if (responseData is Map) {
        userData = Map<String, dynamic>.from(responseData);
      } else {
        print('❌ Unexpected response format: ${responseData.runtimeType}');
        return null;
      }

      print('📋 Parsed user data keys: ${userData.keys.toList()}');

      // Extract user information
      final userId = userData['user_id'] ?? userData['id'] ?? 1;
      final token = userData['token'] ?? userData['access_token'] ?? 'demo_token_${DateTime.now().millisecondsSinceEpoch}';
      final username = userData['username'] ?? 
                      userData['name'] ?? 
                      (userData['user'] != null ? userData['user']['name'] : null) ??
                      email.split('@')[0];
      final userClass = userData['class'] ?? userData['characterClass'] ?? 'Warrior';
      final userLevel = userData['level'] ?? 1;
      
      // Extract role from response - check both top level and user object
      String userRole = 'user'; // default
      if (userData['role'] != null) {
        userRole = userData['role'].toString();
      } else if (userData['user'] != null && userData['user']['role'] != null) {
        userRole = userData['user']['role'].toString();
      }
      print('🔍 Role from API response: $userRole');
      
      // Try to parse JWT token for role information
      if (token != null && token.isNotEmpty) {
        final jwtRole = _parseJwtRole(token);
        if (jwtRole != null) {
          userRole = jwtRole;
          print('🔐 JWT Role found: $jwtRole');
        }
      }
      
      print('🎭 Final user role: $userRole');

      // Create channels from response or use defaults
      List<UserChannel> channels = [];
      
      if (userData.containsKey('channels') && userData['channels'] is List) {
        print('📡 Server provided channels, parsing...');
        final channelsData = userData['channels'] as List;
        
        for (var channelData in channelsData) {
          try {
            if (channelData is String) {
              channels.add(UserChannel(
                id: channelData,
                type: channelData.startsWith('character:') ? 'character' : 'user',
                name: channelData,
                metadata: {'isStringChannel': true},
                isActive: true,
              ));
            } else if (channelData is Map) {
              final channelMap = Map<String, dynamic>.from(channelData);
              channels.add(UserChannel.fromJson(channelMap));
            }
          } catch (e) {
            print('⚠️ Error parsing channel: $e');
          }
        }
      } else {
        print('📡 No channels provided, creating default channels');
        channels = _createDefaultChannels(userId);
      }

      // Create user object
      final user = User(
        id: userId,
        username: username,
        token: token,
        channels: channels,
        permissions: {
          'canCreateCharacter': true,
          'maxCharacters': 5,
          'characterClass': userClass,
          'characterLevel': userLevel,
        },
        role: userRole,
        lastLogin: DateTime.now(),
      );

      print('👤 Created user: ${user.username} (ID: ${user.id})');
      print('📡 Channels: ${user.channels.length}');

      // Save to SharedPreferences
      await _saveUserToPreferences(user);
      
      return user;
    } catch (e) {
      print('❌ Error parsing user data: $e');
      return null;
    }
  }

  Future<User> _createDemoUser(String email) async {
    print('🎭 Creating demo user for: $email');
    
    final user = User(
      id: 1,
      username: 'Admin User',
      token: 'demo_token_${DateTime.now().millisecondsSinceEpoch}',
      channels: _createDefaultChannels(1),
      permissions: {
        'canCreateCharacter': true,
        'maxCharacters': 5,
        'characterClass': 'Warrior',
        'characterLevel': 1,
      },
      role: 'admin', // Demo user is admin
      lastLogin: DateTime.now(),
    );

    await _saveUserToPreferences(user);
    print('✅ Demo user created and saved');
    return user;
  }

  List<UserChannel> _createDefaultChannels(int userId) {
    return [
      UserChannel(
        id: 'user:$userId',
        type: 'user',
        name: 'User Channel',
        metadata: {'userId': userId},
        isActive: true,
      ),
      UserChannel(
        id: 'character:$userId:1',
        type: 'character',
        name: 'Character 1',
        metadata: {
          'userId': userId,
          'characterId': 1,
        },
        isActive: true,
      ),
      UserChannel(
        id: 'global',
        type: 'system',
        name: 'Global Channel',
        metadata: {'isGlobal': true},
        isActive: true,
      ),
    ];
  }

  Future<void> _saveUserToPreferences(User user) async {
    try {
      print('💾 Saving user to SharedPreferences...');
      
      // Save user data
      await SharedPreferencesService.setString('user_id', user.id.toString());
      await SharedPreferencesService.setString('username', user.username);
      await SharedPreferencesService.setString('token', user.token);
      await SharedPreferencesService.setString('user_role', user.role ?? '');
      await SharedPreferencesService.setString('last_login', user.lastLogin?.toIso8601String() ?? '');
      
      // Save channels as JSON
      final channelsJson = jsonEncode(user.channels.map((c) => c.toJson()).toList());
      await SharedPreferencesService.setString('user_channels', channelsJson);
      
      // Save permissions as JSON
      final permissionsJson = jsonEncode(user.permissions);
      await SharedPreferencesService.setString('user_permissions', permissionsJson);
      
      print('✅ User data saved to SharedPreferences');
    } catch (e) {
      print('❌ Error saving user: $e');
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      final userId = await SharedPreferencesService.getString('user_id');
      final username = await SharedPreferencesService.getString('username');
      final token = await SharedPreferencesService.getString('token');
      final role = await SharedPreferencesService.getString('user_role');
      final lastLoginStr = await SharedPreferencesService.getString('last_login');
      final channelsJson = await SharedPreferencesService.getString('user_channels');
      final permissionsJson = await SharedPreferencesService.getString('user_permissions');

      if (userId == null || username == null || token == null) {
        print('❌ No user data found in SharedPreferences');
        return null;
      }

      // Parse channels
      List<UserChannel> channels = [];
      if (channelsJson != null) {
        try {
          final channelsList = jsonDecode(channelsJson) as List;
          channels = channelsList.map((c) => UserChannel.fromJson(c)).toList();
        } catch (e) {
          print('⚠️ Error parsing channels: $e');
        }
      }

      // Parse permissions
      Map<String, dynamic> permissions = {};
      if (permissionsJson != null) {
        try {
          permissions = Map<String, dynamic>.from(jsonDecode(permissionsJson));
        } catch (e) {
          print('⚠️ Error parsing permissions: $e');
        }
      }

      final user = User(
        id: int.parse(userId),
        username: username,
        token: token,
        channels: channels,
        permissions: permissions,
        role: role,
        lastLogin: lastLoginStr != null ? DateTime.tryParse(lastLoginStr) : null,
      );

      print('✅ User loaded from SharedPreferences: ${user.username}');
      print('🎭 User role: ${user.role}');
      print('🎭 isAdmin: ${user.isAdmin}');
      return user;
    } catch (e) {
      print('❌ Error loading user: $e');
      return null;
    }
  }

  Future<void> logout() async {
    try {
      print('🚪 Logging out user...');
      await SharedPreferencesService.clear();
      print('✅ User logged out and data cleared');
    } catch (e) {
      print('❌ Error during logout: $e');
    }
  }

  Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }

  /// Check if current user has admin privileges
  Future<bool> isAdmin() async {
    final user = await getCurrentUser();
    return user?.isAdmin ?? false;
  }

  /// Check if current user has any role (not anonymous)
  Future<bool> hasRole() async {
    final user = await getCurrentUser();
    return user?.role != null;
  }

  // Legacy method for compatibility
  Future<User?> loadUser() async {
    return await getCurrentUser();
  }

  // Get current user token
  Future<String?> get token async {
    final user = await getCurrentUser();
    return user?.token;
  }

  /// Parse JWT token to extract role information
  String? _parseJwtRole(String token) {
    try {
      print('🔍 Parsing JWT token: ${token.substring(0, 50)}...');
      
      // JWT tokens have 3 parts separated by dots
      final parts = token.split('.');
      if (parts.length != 3) {
        print('❌ Invalid JWT format - expected 3 parts, got ${parts.length}');
        return null;
      }

      // Decode the payload (second part)
      final payload = parts[1];
      
      // Add padding if needed for base64 decoding
      final paddedPayload = payload + '=' * (4 - payload.length % 4);
      
      // Decode base64
      final decodedBytes = base64Url.decode(paddedPayload);
      final decodedString = utf8.decode(decodedBytes);
      
      print('🔍 JWT Payload: $decodedString');
      
      // Parse JSON
      final payloadJson = jsonDecode(decodedString) as Map<String, dynamic>;
      print('🔍 JWT Payload JSON: $payloadJson');
      
      // Extract role from various possible fields
      final role = payloadJson['role'] ?? 
                   payloadJson['userRole'] ?? 
                   payloadJson['user_role'] ?? 
                   payloadJson['permissions']?['role'] ??
                   payloadJson['claims']?['role'];
      
      if (role != null) {
        print('✅ JWT Role extracted: $role');
        return role.toString();
      } else {
        print('⚠️ No role found in JWT token');
        return null;
      }
    } catch (e) {
      print('❌ Error parsing JWT token: $e');
      return null;
    }
  }

  // Logout and redirect
  Future<void> logoutAndRedirect() async {
    await logout();
    if (navigatorKey?.currentState != null) {
      navigatorKey!.currentState!.pushNamedAndRemoveUntil('/', (route) => false);
    }
  }

  /// Debug method to parse and log current user's JWT token
  Future<void> debugParseCurrentUserToken() async {
    final user = await getCurrentUser();
    if (user != null && user.token.isNotEmpty) {
      print('🔍 === DEBUGGING CURRENT USER JWT TOKEN ===');
      print('User: ${user.username}');
      print('Token: ${user.token}');
      print('Role from user object: ${user.role}');
      
      // Parse JWT token
      final jwtRole = _parseJwtRole(user.token);
      print('Role from JWT: $jwtRole');
      print('🔍 === END JWT DEBUG ===');
    } else {
      print('❌ No current user or empty token');
    }
  }
}