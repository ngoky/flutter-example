import 'package:defender/services/auth.dart';
import 'package:defender/storages/models/user.dart';
import 'package:flutter/material.dart';

class RoleDebugWidget extends StatefulWidget {
  const RoleDebugWidget({super.key});

  @override
  State<RoleDebugWidget> createState() => _RoleDebugWidgetState();
}

class _RoleDebugWidgetState extends State<RoleDebugWidget> {
  final AuthService _authService = AuthService();
  User? _currentUser;
  String _debugInfo = 'Loading...';

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final user = await _authService.getCurrentUser();
    if (mounted) {
      setState(() {
        _currentUser = user;
        _debugInfo = _buildDebugInfo();
      });
    }
  }

  String _buildDebugInfo() {
    if (_currentUser == null) {
      return 'No user logged in';
    }

    return '''
User: ${_currentUser!.username}
ID: ${_currentUser!.id}
Role: ${_currentUser!.role ?? 'null'}
Is Admin: ${_currentUser!.isAdmin}
Is Normal User: ${_currentUser!.isNormalUser}
Role Display Text: ${_currentUser!.roleDisplayText ?? 'null'}
Token: ${_currentUser!.token.substring(0, 50)}...
''';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Role Debug Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _debugInfo,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                await _authService.debugParseCurrentUserToken();
                await _loadUserInfo();
              },
              child: const Text('Debug JWT Token'),
            ),
          ],
        ),
      ),
    );
  }
}
