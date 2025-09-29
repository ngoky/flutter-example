import 'package:defender/services/auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class StartupScreen extends StatefulWidget {
  @override
  _StartupScreenState createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  final AuthService _authService = AuthService();
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  Future<void> _checkAuthState() async {
    try {
      print('🔍 Checking authentication state...');
      
      // Check if user is logged in
      final isLoggedIn = await _authService.isLoggedIn();
      print('🔐 User logged in: $isLoggedIn');
      
      if (!mounted || _hasNavigated) return;
      
      if (isLoggedIn) {
        final user = await _authService.getCurrentUser();
        print('👤 Current user: ${user?.username}');
        
        // Navigate to products (new default)
        _hasNavigated = true;
        context.go('/');
      } else {
        print('❌ No user found, redirecting to products');
        
        // Navigate to products (new default)
        _hasNavigated = true;
        context.go('/');
      }
    } catch (e) {
      print('❌ Error checking auth state: $e');
      
      if (!mounted || _hasNavigated) return;
      
      // On error, go to products
      _hasNavigated = true;
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1976D2),
              Color(0xFF1565C0),
            ],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo/Icon
              Icon(
                Icons.games,
                size: 80,
                color: Colors.white,
              ),
              SizedBox(height: 24),
              
              // App Title
              Text(
                'Defender Demo',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              
              // Subtitle
              Text(
                'Flutter Demo App',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
              SizedBox(height: 48),
              
              // Loading indicator
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 3,
              ),
              SizedBox(height: 16),
              
              // Loading text
              Text(
                'Loading...',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}