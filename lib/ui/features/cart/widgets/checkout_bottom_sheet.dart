import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../cart/cart_view_model.dart';
import '../../orders/order_view_model.dart';
import '../../auth/auth_view_model.dart';
import '../../../core/app_theme.dart';
import '../../../../domain/models/domain_models.dart';

void showCheckoutDialog(BuildContext context, CartViewModel cart) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final orderVM = sheetContext.watch<OrderViewModel>();
      return Container(
        height: MediaQuery.of(sheetContext).size.height * 0.7,
        decoration: const BoxDecoration(
          color: AppTheme.darkBgColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Your Cart', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(sheetContext),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: cart.items.length,
                itemBuilder: (sheetContext, index) {
                  final item = cart.items[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.product.name),
                    subtitle: Text('${item.quantity} x ${item.product.price} ${item.product.currency}'),
                    trailing: Text(
                      '${item.totalPrice.toStringAsFixed(2)} ${item.product.currency}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(
                  '${cart.totalPrice.toStringAsFixed(2)} USD',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.accentColor),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: orderVM.isLoading 
                ? null 
                : () async {
                    debugPrint('CheckoutDialog: Place Order pressed');
                    final auth = context.read<AuthViewModel>();
                    if (!auth.isLoggedIn) {
                      debugPrint('CheckoutDialog: Not logged in, redirecting');
                      context.push('/login');
                      return;
                    }
                    
                    final isEdit = cart.editingOrderId != null;
                    debugPrint('CheckoutDialog: ${isEdit ? "Updating order ${cart.editingOrderId}" : "Creating order"} with ${cart.items.length} items');
                    
                    final orderItems = cart.items.map((e) => OrderItem(
                      productId: e.product.id,
                      quantity: e.quantity,
                      price: e.product.price,
                    )).toList();

                    if (isEdit) {
                      await orderVM.updateOrderItems(cart.editingOrderId!, orderItems);
                    } else {
                      await orderVM.createOrder(orderItems);
                    }
                    
                    if (!context.mounted) return;
                    
                    if (orderVM.error != null) {
                      debugPrint('CheckoutDialog: Order action failed: ${orderVM.error}');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(orderVM.error!))
                      );
                    } else {
                      debugPrint('CheckoutDialog: Order action success, clearing cart and navigating');
                      cart.clearCart();
                      Navigator.pop(sheetContext);
                      context.push('/orders');
                    }
                  },
              child: orderVM.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Place Order'),
            ),
          ],
        ),
      );
    },
  );
}
