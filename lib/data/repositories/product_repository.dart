import 'package:flutter/foundation.dart';
import '../../domain/models/domain_models.dart';
import '../models/api_models.dart';
import '../services/api_service.dart';

class ProductRepository {
  final ApiService _apiService;

  ProductRepository(this._apiService);

  Future<List<Product>> getProducts({int limit = 20, int offset = 0}) async {
    try {
      debugPrint('ProductRepository: GET /products?limit=$limit&offset=$offset');
      final response = await _apiService.get(
        '/products?limit=$limit&offset=$offset',
        requiresAuth: false,
      );
      
      debugPrint('ProductRepository: Response type: ${response.runtimeType}');
      
      if (response == null) return [];
      
      List<dynamic> data;
      if (response is List) {
        data = response;
      } else if (response is Map && response.containsKey('data')) {
        data = response['data'] is List ? response['data'] : [];
      } else {
        data = [];
      }
      
      debugPrint('ProductRepository: Parsed ${data.length} products from response');
      return data.map((e) => ProductApiModel.fromJson(e).toDomain()).toList();
    } catch (e) {
      debugPrint('ProductRepository: Error fetching products: $e');
      throw Exception('Failed to parse products: $e');
    }
  }

  Future<Product> getProduct(String id) async {
    final response = await _apiService.get('/products/$id', requiresAuth: false);
    
    dynamic data = response;
    if (response is Map && response.containsKey('data')) {
      data = response['data'];
    }
    
    return ProductApiModel.fromJson(data).toDomain();
  }
}
