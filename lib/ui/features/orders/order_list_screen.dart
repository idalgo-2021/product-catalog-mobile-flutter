import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'order_view_model.dart';
import '../../core/server_unavailable_screen.dart';
import 'widgets/order_list_item.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderViewModel>().loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<OrderViewModel>();

    if (viewModel.isServerUnavailable) {
      return ServerUnavailableScreen(
        onRetry: () {
          viewModel.loadOrders();
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
      ),
      body: viewModel.error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text('Failed to load orders', style: TextStyle(fontSize: 18)),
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
                    onPressed: viewModel.loadOrders,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            )
          : viewModel.isLoading && viewModel.orders.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : viewModel.orders.isEmpty
                  ? const Center(child: Text('No orders found'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: viewModel.orders.length,
                      itemBuilder: (context, index) {
                        final order = viewModel.orders[index];
                        return OrderListItem(order: order);
                      },
                    ),
    );
  }
}

