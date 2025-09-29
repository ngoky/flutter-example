import 'package:defender/storages/models/base_model.dart';

class User extends BaseModel {
  final int id;
  final String username;
  final String token;
  final List<UserChannel> channels;
  final Map<String, dynamic> permissions;
  final String? role; // User role (admin, user, etc.)
  DateTime? lastLogin;

  User({
    required this.id,
    required this.username, 
    required this.token, 
    required this.channels,
    required this.permissions,
    this.role,
    this.lastLogin = null
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] ?? 0,
    username: json['username'],
    token: json['token'],
    channels: (json['channels'] as List<dynamic>?)
        ?.map((c) => UserChannel.fromJson(c))
        .toList() ?? [],
    permissions: json['permissions'] ?? {},
    role: json['role']?.toString(),
    lastLogin: json['lastLogin'] != null ? DateTime.parse(json['lastLogin']) : null
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'token': token,
    'channels': channels.map((c) => c.toJson()).toList(),
    'permissions': permissions,
    'role': role,
    'lastLogin': lastLogin?.toIso8601String(),
  };

  /// Check if user is an admin
  bool get isAdmin => role?.toLowerCase() == 'admin';

  /// Check if user is a normal user (has a role but not admin)
  bool get isNormalUser => role != null && role!.toLowerCase() != 'admin';

  /// Check if user is anonymous (no role or not logged in)
  bool get isAnonymous => role == null;

  /// Get the display text based on user role
  String? get roleDisplayText {
    if (isAdmin) return 'Admin';
    if (isNormalUser) return 'User';
    return null; // Anonymous user - no text
  }
}

/// Represents a WebSocket channel for user character updates
class UserChannel {
  final String id;
  final String type;
  final String name;
  final Map<String, dynamic> metadata;
  final bool isActive;

  UserChannel({
    required this.id,
    required this.type,
    required this.name,
    this.metadata = const {},
    this.isActive = true,
  });

  factory UserChannel.fromJson(Map<String, dynamic> json) => UserChannel(
    id: json['id'] ?? '',
    type: json['type'] ?? 'character',
    name: json['name'] ?? '',
    metadata: json['metadata'] ?? {},
    isActive: json['isActive'] ?? true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'name': name,
    'metadata': metadata,
    'isActive': isActive,
  };

  /// Get the channel ID in format userId:characterId
  String get channelId => id;
  
  /// Check if this channel is for character updates
  bool get isCharacterChannel => type == 'character';
}
