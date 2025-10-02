import 'package:defender/screens/character_detail.dart';
import 'package:defender/screens/demo_screen.dart';
import 'package:defender/screens/login.dart';
import 'package:defender/screens/products_screen.dart';
import 'package:defender/screens/product_detail_screen.dart';
import 'package:defender/screens/cart_screen.dart';
import 'package:defender/screens/admin/admin_dashboard.dart';
import 'package:defender/screens/admin/admin_users.dart';
import 'package:defender/screens/admin/admin_products.dart';
import 'package:defender/screens/admin/admin_categories.dart';
import 'package:defender/screens/admin/admin_orders.dart';
import 'package:defender/screens/admin/edit_product_screen.dart';
import 'package:defender/widgets/admin_guard.dart';
import 'package:defender/screens/register.dart';
import 'package:defender/screens/selection.dart';
import 'package:defender/screens/startup.dart';
import 'package:defender/services/auth.dart';
import 'package:defender/services/navigation_service.dart';
import 'package:defender/storages/models/character.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setUrlStrategy(PathUrlStrategy());
  
  final navigatorKey = GlobalKey<NavigatorState>();
  AuthService().navigatorKey = navigatorKey;
  runApp(MyApp(navigatorKey: navigatorKey));
}

class MyApp extends StatelessWidget {
  final GlobalKey<NavigatorState> navigatorKey;

  MyApp({super.key, required this.navigatorKey});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Defender Game',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      routerConfig: _buildRouter(),
    );
  }

  GoRouter _buildRouter() {
    return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => _buildPageWithSlideTransition(
          child: ProductsScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/startup',
        pageBuilder: (context, state) => _buildPageWithSlideTransition(
          child: StartupScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _buildPageWithSlideTransition(
          child: LoginScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) => _buildPageWithSlideTransition(
          child: RegisterScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/character-detail',
        pageBuilder: (context, state) => _buildPageWithSlideTransition(
          child: CharacterDetailScreen(
            character: state.extra as Character?,
          ),
          state: state,
        ),
      ),
      GoRoute(
        path: '/selection',
        pageBuilder: (context, state) => _buildPageWithSlideTransition(
          child: CharacterSelectionScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/demo/:id',
        pageBuilder: (context, state) {
          final idStr = state.pathParameters['id'];
          final id = int.tryParse(idStr ?? '');
          
          if (id == null) {
            return _buildPageWithSlideTransition(
              child: Scaffold(
                body: Center(
                  child: Text('Invalid character ID'),
                ),
              ),
              state: state,
            );
          }

          return _buildPageWithSlideTransition(
            child: DemoScreen(characterId: id),
            state: state,
          );
        },
      ),
      GoRoute(
        path: '/products',
        pageBuilder: (context, state) => _buildPageWithSlideTransition(
          child: ProductsScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/products/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'];
          
          if (id == null || id.isEmpty) {
            return _buildPageWithSlideTransition(
              child: Scaffold(
                appBar: AppBar(title: const Text('Product Not Found')),
                body: const Center(
                  child: Text('Invalid product ID'),
                ),
              ),
              state: state,
            );
          }

          return _buildPageWithSlideTransition(
            child: ProductDetailScreen(productId: id),
            state: state,
          );
        },
      ),
      GoRoute(
        path: '/cart',
        pageBuilder: (context, state) => _buildPageWithSlideTransition(
          child: CartScreen(),
          state: state,
        ),
      ),
      
      // Admin routes (protected by AdminGuard)
      GoRoute(
        path: '/admin',
        pageBuilder: (context, state) => _buildPageWithSlideTransition(
          child: const AdminGuard(
            child: AdminDashboard(),
          ),
          state: state,
        ),
      ),
      GoRoute(
        path: '/admin/users',
        pageBuilder: (context, state) => _buildPageWithSlideTransition(
          child: const AdminGuard(
            child: AdminUsers(),
          ),
          state: state,
        ),
      ),
      GoRoute(
        path: '/admin/products',
        pageBuilder: (context, state) => _buildPageWithSlideTransition(
          child: const AdminGuard(
            child: AdminProducts(),
          ),
          state: state,
        ),
      ),
      GoRoute(
        path: '/admin/categories',
        pageBuilder: (context, state) => _buildPageWithSlideTransition(
          child: const AdminGuard(
            child: AdminCategories(),
          ),
          state: state,
        ),
      ),
      GoRoute(
        path: '/admin/orders',
        pageBuilder: (context, state) => _buildPageWithSlideTransition(
          child: const AdminGuard(
            child: AdminOrders(),
          ),
          state: state,
        ),
      ),
      GoRoute(
        path: '/admin/products/:id',
        pageBuilder: (context, state) {
          final productId = state.pathParameters['id']!;
          print('🔍 EditProductScreen route called with productId: $productId');
          print('🔍 Full path: ${state.uri.path}');
          return _buildPageWithSlideTransition(
            child: AdminGuard(
              child: EditProductScreen(productId: productId),
            ),
            state: state,
          );
        },
      ),
    ],
    );
  }

  // Custom page transition with slide animation
  Page _buildPageWithSlideTransition({
    required Widget child,
    required GoRouterState state,
  }) {
    final navigationService = NavigationService();
    final currentRoute = state.uri.path;
    
    // Track navigation
    navigationService.addRoute(currentRoute);
    
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // Check if this is a back navigation
        final isBack = navigationService.isBackNavigation(currentRoute);
        
        if (isBack) {
          // Back navigation: slide from left to right
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(-1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            )),
            child: child,
          );
        } else {
          // Forward navigation: slide from right to left (default)
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            )),
            child: child,
          );
        }
      },
    );
  }
}

