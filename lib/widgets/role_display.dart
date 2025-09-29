import 'package:defender/services/auth.dart';
import 'package:defender/storages/models/user.dart';
import 'package:flutter/material.dart';

class RoleDisplay extends StatefulWidget {
  const RoleDisplay({super.key});

  @override
  State<RoleDisplay> createState() => _RoleDisplayState();
}

class _RoleDisplayState extends State<RoleDisplay> {
  final AuthService _authService = AuthService();
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final user = await _authService.getCurrentUser();
    if (mounted) {
      setState(() {
        _currentUser = user;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final roleText = _currentUser?.roleDisplayText;
    
    // Don't show anything for anonymous users
    if (roleText == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _currentUser?.isAdmin == true ? Colors.red : Colors.blue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        roleText,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
