// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/services/auth_service.dart';
import 'data/services/api_service.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/product_repository.dart';
import 'data/repositories/order_repository.dart';

import 'ui/features/auth/auth_view_model.dart';
import 'ui/features/catalog/catalog_view_model.dart';
import 'ui/features/orders/order_view_model.dart';
import 'ui/features/cart/cart_view_model.dart';

import 'ui/core/app_theme.dart';
import 'ui/core/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthService _authService;
  late final ApiService _apiService;
  late final AuthRepository _authRepository;
  late final ProductRepository _productRepository;
  late final OrderRepository _orderRepository;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();

    _initializeApp();
  }

  Future<void> _initializeApp() async {
    _authService = AuthService();
    await _authService.init();                    // ← инициализация Hive box

    _apiService = ApiService(_authService);

    _authRepository = AuthRepository(_apiService, _authService);
    _authService.setAuthRepository(_authRepository);

    _productRepository = ProductRepository(_apiService);
    _orderRepository = OrderRepository(_apiService);

    _appRouter = AppRouter(_authService);

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Пока идёт инициализация — можно показать splash screen
    if (!_authService.isInitialized) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

     return MultiProvider(
       providers: [
         ChangeNotifierProvider(create: (_) => AuthViewModel(_authRepository, _authService)),
         ChangeNotifierProvider(create: (_) => CatalogViewModel(_productRepository)),
         ChangeNotifierProvider(create: (_) => OrderViewModel(_orderRepository)),
         ChangeNotifierProvider(create: (_) => CartViewModel()),
       ],
      child: MaterialApp.router(
        title: 'Product Catalog Pro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: _appRouter.router,
      ),
    );
  }
}