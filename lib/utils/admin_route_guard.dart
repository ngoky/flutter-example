import 'package:defender/services/auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminRouteGuard {
  static final AuthService _authService = AuthService();

  /// Check if user has admin access before navigating to admin routes
  static Future<bool> canAccessAdmin() async {
    try {
      final isLoggedIn = await _authService.isLoggedIn();
      if (!isLoggedIn) return false;

      final user = await _authService.getCurrentUser();
      return user?.isAdmin ?? false;
    } catch (e) {
      print('❌ Error checking admin access: $e');
      return false;
    }
  }

  /// Navigate to admin route with permission check
  static Future<void> navigateToAdmin(BuildContext context, String route) async {
    final hasAccess = await canAccessAdmin();
    
    if (hasAccess) {
      context.go(route);
    } else {
      _showAccessDeniedDialog(context);
    }
  }

  /// Show access denied dialog
  static void _showAccessDeniedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.block, color: Colors.red),
            const SizedBox(width: 8),
            const Text('Access Denied'),
          ],
        ),
        content: const Text(
          'You need admin privileges to access this area. Please log in with an admin account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/login');
            },
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }

  /// Check admin access and redirect if not authorized
  static Future<void> checkAndRedirect(BuildContext context) async {
    final hasAccess = await canAccessAdmin();
    
    if (!hasAccess) {
      // Show a brief message before redirecting
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Admin access required. Redirecting...'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      
      // Redirect to home page
      Future.delayed(const Duration(seconds: 2), () {
        if (context.mounted) {
          context.go('/');
        }
      });
    }
  }
}
