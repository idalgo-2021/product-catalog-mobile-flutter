import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../domain/models/domain_models.dart';
import '../models/api_models.dart';
import '../services/api_service.dart';

class OrderRepository {
  final ApiService _apiService;

  OrderRepository(this._apiService);

  Future<List<Order>> getOrders({int limit = 20, int offset = 0}) async {
    final response = await _apiService.get(
      '/orders?limit=$limit&offset=$offset',
    );
    
    List<dynamic> data;
    if (response is List) {
      data = response;
    } else if (response is Map && response.containsKey('data')) {
      data = response['data'] is List ? response['data'] : [];
    } else {
      data = [];
    }
    
    return data.map((e) => OrderApiModel.fromJson(e).toDomain()).toList();
  }

  Future<Order> createOrder(List<OrderItem> items) async {
    final response = await _apiService.post(
      '/orders',
      body: {
        'items': items.map((e) => {
          'product_id': e.productId,
          'quantity': e.quantity,
        }).toList()
      },
    );
    
    dynamic data = response;
    if (response is Map && response.containsKey('data')) {
      data = response['data'];
    }
    
    return OrderApiModel.fromJson(data).toDomain();
  }

  Future<Order> getOrder(String id) async {
    final response = await _apiService.get('/orders/$id');
    
    dynamic data = response;
    if (response is Map && response.containsKey('data')) {
      data = response['data'];
    }
    
    return OrderApiModel.fromJson(data).toDomain();
  }

  Future<Order> updateOrderItems(String id, List<OrderItem> items) async {
    final body = {
        'items': items.map((e) => {
          'product_id': e.productId,
          'quantity': e.quantity,
        }).toList()
      };
    debugPrint('OrderRepository: Updating order $id with body: ${jsonEncode(body)}');
    
    final response = await _apiService.patch(
      '/orders/$id',
      body: body,
    );
    
    dynamic data = response;
    if (response is Map && response.containsKey('data')) {
      data = response['data'];
    }
    
    return OrderApiModel.fromJson(data).toDomain();
  }

  Future<Order> updateOrderStatus(String id, OrderStatus status) async {
    final response = await _apiService.patch(
      '/orders/$id',
      body: {'status': status.name},
    );
    
    dynamic data = response;
    if (response is Map && response.containsKey('data')) {
      data = response['data'];
    }
    
    return OrderApiModel.fromJson(data).toDomain();
  }
}
