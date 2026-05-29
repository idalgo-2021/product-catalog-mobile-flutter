import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../../domain/models/domain_models.dart';
import '../../../core/app_theme.dart';
import '../../cart/cart_view_model.dart';
import '../../catalog/catalog_view_model.dart';
import '../order_view_model.dart';
import 'status_badge.dart';

class OrderListItem extends StatefulWidget {
  final Order order;
  const OrderListItem({super.key, required this.order});

  @override
  State<OrderListItem> createState() => _OrderListItemState();
}

class _OrderListItemState extends State<OrderListItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final orderId = order.id.length > 8 ? order.id.substring(0, 8) : order.id;
    final totalUnits = order.items.fold<int>(0, (sum, item) => sum + item.quantity);
    
    final isPending = order.status == OrderStatus.pending;
    final isConfirmed = order.status == OrderStatus.confirmed;
    
    final canCancel = isPending || isConfirmed;
    final canConfirm = isPending;
    final canEdit = isPending;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Order #$orderId',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            DateFormat('MMM dd, yyyy HH:mm').format(order.createdAt),
            style: const TextStyle(color: Colors.white60),
          ),
          const Divider(height: 32, color: Colors.white12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$totalUnits ${totalUnits == 1 ? 'unit' : 'units'}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  Text(
                    '${order.items.length} ${order.items.length == 1 ? 'item' : 'items'}',
                    style: const TextStyle(fontSize: 12, color: Colors.white38),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    '${order.total} ${order.currency}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.accentColor,
                    ),
                  ),
                  IconButton(
                    icon: Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
                    onPressed: () => setState(() => _isExpanded = !_isExpanded),
                  ),
                ],
              ),
            ],
          ),
          if (_isExpanded) ...[
            const SizedBox(height: 16),
            const Text('Contents:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70)),
            const SizedBox(height: 8),
            ...order.items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${item.quantity}x Product ${item.productId.substring(0, 5)}...'),
                  Text('${item.price} ${order.currency}'),
                ],
              ),
            )),
          ],
          if (canCancel || canConfirm || canEdit) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                if (canEdit)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: OutlinedButton(
                        onPressed: () async {
                          final cart = context.read<CartViewModel>();
                          final catalog = context.read<CatalogViewModel>();
                          
                          cart.clearCart();
                          cart.setEditingOrder(order.id);
                          
                          for (var item in order.items) {
                            final product = catalog.products.firstWhere(
                              (p) => p.id == item.productId,
                              orElse: () => Product(
                                id: item.productId,
                                name: 'Product ${item.productId.substring(0, 5)}',
                                price: item.price,
                                currency: order.currency,
                                description: '',
                              ),
                            );
                            for (int i = 0; i < item.quantity; i++) {
                              cart.addToCart(product);
                            }
                          }
                          
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Order loaded to cart for editing. Original order cancelled.')),
                            );
                            context.go('/catalog');
                          }
                        },
                        child: const Text('Edit'),
                      ),
                    ),
                  ),
                if (canConfirm)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ElevatedButton(
                        onPressed: () {
                          context.read<OrderViewModel>().updateOrderStatus(order.id, OrderStatus.confirmed);
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                        child: const Text('Confirm'),
                      ),
                    ),
                  ),
                if (canCancel)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _showCancelDialog(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Order'),
        content: const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              context.read<OrderViewModel>().updateOrderStatus(widget.order.id, OrderStatus.cancelled);
              Navigator.pop(dialogContext);
            },
            child: const Text('Yes, Cancel', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
