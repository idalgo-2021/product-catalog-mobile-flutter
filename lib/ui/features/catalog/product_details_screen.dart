import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'catalog_view_model.dart';
import '../cart/cart_view_model.dart';
import '../../core/app_theme.dart';
import '../../core/server_unavailable_screen.dart';
import '../../../domain/models/domain_models.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String id;
  const ProductDetailsScreen({super.key, required this.id});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _selectedImageIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogViewModel>().loadProductDetails(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CatalogViewModel>();
    final product = viewModel.selectedProduct;

    if (viewModel.isServerUnavailable) {
      return ServerUnavailableScreen(
        onRetry: () => viewModel.loadProductDetails(widget.id),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(product?.name ?? 'Product Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        color: Colors.grey[900],
        child: product == null && !viewModel.isLoading
            ? const Center(child: Text('Product not found', style: TextStyle(fontSize: 20)))
            : viewModel.isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildImageSection(product!),
                        Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      product.name,
                                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Text(
                                    '${product.price} ${product.currency}',
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.accentColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),

                              if (product.description.isNotEmpty) ...[
                                const Text('Description',
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 10),
                                Text(
                                  product.description,
                                  style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.white70),
                                ),
                              ],

                              if (product.attributes.isNotEmpty) ...[
                                const SizedBox(height: 32),
                                const Text('Specifications',
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 12),
                                ...product.attributes.entries.map((e) => Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 6),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('${e.key}: ', style: const TextStyle(fontWeight: FontWeight.bold)),
                                          Expanded(child: Text(e.value.toString())),
                                        ],
                                      ),
                                    )),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
      bottomNavigationBar: product == null ? null : _CartBottomBar(product: product),
    );
  }

  Widget _buildImageSection(Product product) {
    final images = product.images;

    if (images.isNotEmpty) {
      return Column(
        children: [
          CachedNetworkImage(
            imageUrl: images[_selectedImageIndex.clamp(0, images.length - 1)],
            width: double.infinity,
            height: 350,
            fit: BoxFit.cover,
            placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
            errorWidget: (_, __, ___) => Container(
              height: 350,
              color: Colors.grey[800],
              child: const Icon(Icons.broken_image_outlined, size: 80),
            ),
          ),
          if (images.length > 1)
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: images.length,
                itemBuilder: (context, index) {
                  final isSelected = _selectedImageIndex == index;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedImageIndex = index),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected ? AppTheme.accentColor : Colors.transparent,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: CachedNetworkImage(
                            imageUrl: images[index],
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      );
    }

    if (product.imageUrl?.isNotEmpty == true) {
      return CachedNetworkImage(
        imageUrl: product.imageUrl!,
        width: double.infinity,
        height: 350,
        fit: BoxFit.cover,
        placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
        errorWidget: (_, __, ___) => Container(
          height: 350,
          color: Colors.grey[800],
          child: const Icon(Icons.broken_image_outlined, size: 80),
        ),
      );
    }

    return Container(
      height: 350,
      color: Colors.grey[800],
      child: const Icon(Icons.shopping_bag_outlined, size: 100, color: Colors.white38),
    );
  }
}

class _CartBottomBar extends StatelessWidget {
  final Product product;

  const _CartBottomBar({required this.product});

  @override
  Widget build(BuildContext context) {
    final cartViewModel = context.watch<CartViewModel>();
    final quantity = cartViewModel.getProductQuantity(product.id);

    return Container(
      color: AppTheme.surfaceColor,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: quantity == 0
          ? SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => cartViewModel.addToCart(product),
                icon: const Icon(Icons.add_shopping_cart, color: Colors.black),
                label: const Text('Add to Cart',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.accentColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('In Cart:', style: TextStyle(fontSize: 16, color: Colors.white70)),
                  const SizedBox(width: 16),
                  InkWell(
                    onTap: () => cartViewModel.removeFromCart(product.id),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.remove, size: 20),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text('$quantity', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                  InkWell(
                    onTap: () => cartViewModel.addToCart(product),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.accentColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.add, size: 20, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}