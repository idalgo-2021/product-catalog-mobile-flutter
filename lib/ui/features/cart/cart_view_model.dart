import 'package:flutter/material.dart';
import '../../../domain/models/domain_models.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get totalPrice => product.price * quantity;
}

class CartViewModel extends ChangeNotifier {
  final Map<String, CartItem> _items = {};
  String? _editingOrderId;

  String? get editingOrderId => _editingOrderId;

  void setEditingOrder(String? id) {
    _editingOrderId = id;
    notifyListeners();
  }

  List<CartItem> get items => _items.values.toList();

  int get totalItems => _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => _items.values.fold(0.0, (sum, item) => sum + item.totalPrice);

  bool get isEmpty => _items.isEmpty;

  void addToCart(Product product) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity++;
    } else {
      _items[product.id] = CartItem(product: product);
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items[productId]!.quantity--;
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  int getProductQuantity(String productId) {
    return _items[productId]?.quantity ?? 0;
  }

  void clearCart() {
    _items.clear();
    _editingOrderId = null;
    notifyListeners();
  }
}
