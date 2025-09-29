import 'package:defender/services/auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminGuard extends StatefulWidget {
  final Widget child;
  
  const AdminGuard({
    super.key,
    required this.child,
  });

  @override
  State<AdminGuard> createState() => _AdminGuardState();
}

class _AdminGuardState extends State<AdminGuard> {
  final AuthService _authService = AuthService();
  bool _isLoading = true;
  bool _isAdmin = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkAdminAccess();
  }

  Future<void> _checkAdminAccess() async {
    try {
      // Check if user is logged in
      final isLoggedIn = await _authService.isLoggedIn();
      
      if (!isLoggedIn) {
        setState(() {
          _isLoading = false;
          _isAdmin = false;
          _error = 'Please log in to access admin panel';
        });
        return;
      }

      // Get current user and check role
      final user = await _authService.getCurrentUser();
      
      if (user == null) {
        setState(() {
          _isLoading = false;
          _isAdmin = false;
          _error = 'User not found';
        });
        return;
      }

      // Check if user is admin
      final isAdmin = user.isAdmin;
      
      setState(() {
        _isLoading = false;
        _isAdmin = isAdmin;
        _error = isAdmin ? null : 'Access denied. Admin privileges required.';
      });

      // If not admin, redirect after a short delay
      if (!isAdmin) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            context.go('/');
          }
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isAdmin = false;
        _error = 'Error checking permissions: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              const Text(
                'Checking admin permissions...',
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isAdmin) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.block,
                  size: 80,
                  color: Colors.red.shade400,
                ),
                const SizedBox(height: 24),
                Text(
                  'Access Denied',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade700,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _error ?? 'Admin privileges required',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => context.go('/'),
                  icon: const Icon(Icons.home),
                  label: const Text('Go to Home'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Login as Admin'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // User is admin, show the protected content
    return widget.child;
  }
}
