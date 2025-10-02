import 'package:defender/services/auth.dart';
import 'package:defender/storages/models/user.dart';
import 'package:defender/widgets/login_popup.dart';
import 'package:defender/utils/admin_route_guard.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AccountIcon extends StatefulWidget {
  const AccountIcon({super.key});

  @override
  State<AccountIcon> createState() => _AccountIconState();
}

class _AccountIconState extends State<AccountIcon> {
  final AuthService _authService = AuthService();
  User? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    try {
      final isLoggedIn = await _authService.isLoggedIn();
      if (isLoggedIn) {
        final user = await _authService.getCurrentUser();
        setState(() {
          _currentUser = user;
          _isLoading = false;
        });
      } else {
        setState(() {
          _currentUser = null;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _currentUser = null;
        _isLoading = false;
      });
    }
  }

  void _showLoginPopup() {
    showDialog(
      context: context,
      builder: (context) => const LoginPopup(),
    ).then((_) {
      // Refresh login status after popup closes
      _checkLoginStatus();
    });
  }

  void _showAccountMenu() {
    print('🔍 Account Menu - User role: ${_currentUser?.role}');
    print('🔍 Account Menu - isAdmin: ${_currentUser?.isAdmin}');
    print('🔍 Account Menu - isNormalUser: ${_currentUser?.isNormalUser}');
    print('🔍 Account Menu - roleDisplayText: ${_currentUser?.roleDisplayText}');
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            
            // User info
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.green,
                  radius: 25,
                  child: Text(
                    (_currentUser?.username != null 
                        ? _currentUser!.username.substring(0, 1) 
                        : 'U').toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentUser?.username ?? 'User',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            (_currentUser?.id ?? 0).toString(),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                          if (_currentUser?.roleDisplayText != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _currentUser?.isAdmin == true 
                                    ? Colors.red.withOpacity(0.1)
                                    : Colors.blue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _currentUser?.isAdmin == true 
                                      ? Colors.red.withOpacity(0.3)
                                      : Colors.blue.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                _currentUser!.roleDisplayText!,
                                style: TextStyle(
                                  color: _currentUser?.isAdmin == true 
                                      ? Colors.red[700]
                                      : Colors.blue[700],
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Role-based menu options
            if (_currentUser?.isAdmin == true) ...[
              // Admin options
              ListTile(
                leading: const Icon(Icons.admin_panel_settings, color: Colors.red),
                title: const Text('Admin Panel'),
                subtitle: const Text('Manage system settings'),
                onTap: () {
                  Navigator.pop(context);
                  AdminRouteGuard.navigateToAdmin(context, '/admin');
                },
              ),
              // View Cart option for admin
              ListTile(
                leading: const Icon(Icons.shopping_cart, color: Colors.blue),
                title: const Text('View Cart'),
                subtitle: const Text('View your shopping cart'),
                onTap: () {
                  Navigator.pop(context);
                  context.go('/cart');
                },
              ),
            ] else if (_currentUser?.isNormalUser == true) ...[
              // Normal user options
              ListTile(
                leading: const Icon(Icons.shopping_cart, color: Colors.blue),
                title: const Text('View Cart'),
                subtitle: const Text('View your shopping cart'),
                onTap: () {
                  Navigator.pop(context);
                  context.go('/cart');
                },
              ),
            ],
            
            // Logout option (always available for logged-in users)
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                Navigator.pop(context);
                await _authService.logout();
                _checkLoginStatus();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Logged out successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    return GestureDetector(
      onTap: _currentUser != null ? _showAccountMenu : _showLoginPopup,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: _currentUser != null ? Colors.green : Colors.grey,
          shape: BoxShape.circle,
        ),
        child: Icon(
          _currentUser != null ? Icons.person : Icons.person_outline,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }
}
