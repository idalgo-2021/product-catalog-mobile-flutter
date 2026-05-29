import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'catalog_view_model.dart';
import '../auth/auth_view_model.dart';
import '../cart/cart_view_model.dart';
import '../orders/order_view_model.dart';
import '../../core/app_theme.dart';
import '../../core/server_unavailable_screen.dart';
import 'widgets/product_card.dart';
import '../cart/widgets/checkout_bottom_sheet.dart';
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   context.read<AuthViewModel>().checkLoginStatus();
    //   context.read<CatalogViewModel>().loadProducts();
    // });
      
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();   // Выносим логику в отдельный метод
    });
  }

  // Новый метод
  Future<void> _initializeData() async {
    final catalogVM = context.read<CatalogViewModel>();
    
    await catalogVM.loadProducts();

    if (!mounted) return;

    if (catalogVM.isServerUnavailable || catalogVM.error != null) {
      return; // Не проверяем авторизацию при проблемах с сервером
    }

    final authVM = context.read<AuthViewModel>();
    await authVM.checkLoginStatus();
  }


  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<CatalogViewModel>().loadMoreProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CatalogViewModel>();
    final authViewModel = context.watch<AuthViewModel>();
    final cartViewModel = context.watch<CartViewModel>();

    final isServerDown = viewModel.isServerUnavailable;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product catalog'),
        actions: [
          if (!isServerDown) ...[
            if (authViewModel.isLoggedIn)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.accentColor.withValues(alpha: 0.3)),
                  ),
                  padding: const EdgeInsets.only(left: 12, right: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.person, size: 16, color: AppTheme.accentColor),
                      const SizedBox(width: 6),
                      Text(
                        authViewModel.email?.split('@').first ?? 'User',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(Icons.logout, size: 18),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () async {
                          await authViewModel.logout();
                          
                          if (!context.mounted) return;
                          context.read<OrderViewModel>().clearOrders();
                          context.read<CartViewModel>().clearCart();
                          context.go('/login');
                        },
                      ),
                    ],
                  ),
                ),
              )
            else
              TextButton.icon(
                onPressed: () => context.push('/login'),
                icon: const Icon(Icons.login),
                label: const Text('Login'),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
              ),
          ],
        ],
      ),
      bottomNavigationBar: isServerDown
          ? null
          : Container(
        color: AppTheme.surfaceColor,
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: SafeArea(
          child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            if (authViewModel.isLoggedIn)
                InkWell(
                  onTap: () => context.push('/orders'),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.list_alt, color: Colors.white),
                      SizedBox(height: 4),
                      Text('Orders', style: TextStyle(fontSize: 12, color: Colors.white)),
                    ],
                  ),
                ),
              InkWell(
                onTap: () {
                  if (cartViewModel.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Cart is empty')),
                    );
                  } else {
                    showCheckoutDialog(context, cartViewModel);
                  }
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.shopping_cart_outlined, color: Colors.white),
                        if (cartViewModel.totalItems > 0)
                          Positioned(
                            right: -8,
                            top: -4,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppTheme.accentColor,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${cartViewModel.totalItems}',
                                style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text('Cart', style: TextStyle(fontSize: 12, color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: viewModel.isServerUnavailable
          ? ServerUnavailableScreen(
              onRetry: viewModel.loadProducts,
            )
          : viewModel.error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 100, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading products',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      viewModel.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: viewModel.loadProducts,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(200, 50)),
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            )
          : viewModel.isLoading && viewModel.products.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : viewModel.products.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.inventory_2_outlined, size: 64, color: Colors.white24),
                          const SizedBox(height: 16),
                          const Text('No products found', style: TextStyle(color: Colors.white38)),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: viewModel.loadProducts,
                            child: const Text('Refresh'),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: viewModel.loadProducts,
                      child: GridView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.65,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: viewModel.products.length + (viewModel.hasMore || viewModel.isLoadingMore || viewModel.loadMoreError != null ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= viewModel.products.length) {
                            // Pagination footer: loading indicator or inline retry
                            if (viewModel.loadMoreError != null) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.error_outline, size: 32, color: Colors.red),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Failed to load more',
                                      style: TextStyle(color: Colors.white70, fontSize: 12),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 8),
                                    TextButton(
                                      onPressed: viewModel.retryLoadMore,
                                      child: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              );
                            }
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          final product = viewModel.products[index];
                          return ProductCard(
                            product: product,
                            onTap: () => context.push('/catalog/product/${product.id}'),
                          );
                        },
                      ),
                    ),
    );
  }
}
