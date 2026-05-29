import 'package:go_router/go_router.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/catalog/catalog_screen.dart';
import '../features/catalog/product_details_screen.dart';
import '../features/orders/order_list_screen.dart';
import '../../data/services/auth_service.dart';

class AppRouter {
  final AuthService _authService;

  AppRouter(this._authService);

  late final router = GoRouter(
    initialLocation: '/catalog',
    refreshListenable: null, // We could add a Listenable for auth state
    redirect: (context, state) async {
      final isLoggedIn = await _authService.hasToken();
      final path = state.matchedLocation;
      
      // Public routes: Login, Register, and Catalog
      final isPublicRoute = path == '/login' || path == '/register' || path.startsWith('/catalog');

      if (!isLoggedIn && !isPublicRoute) {
        // Redirect to login if trying to access protected routes (like /orders)
        return '/login';
      }
      
      if (isLoggedIn && (path == '/login' || path == '/register')) {
        // Redirect logged-in users away from auth screens
        return '/catalog';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/catalog',
        builder: (context, state) => const CatalogScreen(),
        routes: [
          GoRoute(
            path: 'product/:id',
            builder: (context, state) => ProductDetailsScreen(id: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrderListScreen(),
      ),
    ],
  );
}
