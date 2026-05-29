// lib/presentation/view_models/order_view_model.dart

import 'package:flutter/material.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/services/api_exceptions.dart';
import '../../../domain/models/domain_models.dart';

class OrderViewModel extends ChangeNotifier {
  final OrderRepository _orderRepository;

  OrderViewModel(this._orderRepository);

  List<Order> _orders = [];
  List<Order> get orders => _orders;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  bool _isServerUnavailable = false;
  bool get isServerUnavailable => _isServerUnavailable;

  void clearOrders() {
    _orders = [];
    _error = null;
    notifyListeners();
  }

  Future<void> loadOrders() async {
    _isLoading = true;
    _error = null;
    _isServerUnavailable = false;
    _orders = []; // Clear current orders immediately to avoid stale data
    notifyListeners();

    try {
      _orders = await _orderRepository.getOrders();
    } on HttpException catch (e) {
      if (e is NetworkException) {
        _isServerUnavailable = true;
        debugPrint('OrderViewModel: Network error: $e');
      } else if (e.statusCode >= 500) {
        _isServerUnavailable = true;
        debugPrint('OrderViewModel: Server error: $e');
      } else {
        _error = e.toString();
        debugPrint('OrderViewModel: HTTP error: $e');
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createOrder(List<OrderItem> items) async {
    _isLoading = true;
    _error = null;
    _isServerUnavailable = false;
    notifyListeners();

    try {
      await _orderRepository.createOrder(items);
      await loadOrders();
    } on HttpException catch (e) {
      if (e is NetworkException) {
        _isServerUnavailable = true;
        debugPrint('OrderViewModel: Network error: $e');
      } else if (e.statusCode >= 500) {
        _isServerUnavailable = true;
        debugPrint('OrderViewModel: Server error: $e');
      } else {
        _error = e.toString();
        debugPrint('OrderViewModel: HTTP error: $e');
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateOrderItems(String id, List<OrderItem> items) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _orderRepository.updateOrderItems(id, items);
      await loadOrders();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateOrderStatus(String id, OrderStatus status) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _orderRepository.updateOrderStatus(id, status);
      await loadOrders();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
