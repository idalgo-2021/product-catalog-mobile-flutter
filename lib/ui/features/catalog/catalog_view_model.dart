import 'package:flutter/material.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/services/api_exceptions.dart';
import '../../../domain/models/domain_models.dart';

class CatalogViewModel extends ChangeNotifier {
  final ProductRepository _productRepository;

  CatalogViewModel(this._productRepository);

  List<Product> _products = [];
  List<Product> get products => _products;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  String? _error;
  String? get error => _error;

  String? _loadMoreError;
  String? get loadMoreError => _loadMoreError;

  bool _isServerUnavailable = false;
  bool get isServerUnavailable => _isServerUnavailable;

  // Pagination
  final int _limit = 20;
  int _offset = 0;
  bool _hasMore = true;
  bool get hasMore => _hasMore;

  /// Load initial products (reset list)
  Future<void> loadProducts() async {
    _isLoading = true;
    _error = null;
    _loadMoreError = null;
    _isServerUnavailable = false;
    _offset = 0;
    _hasMore = true;
    notifyListeners();
    try {
      final fetched = await _productRepository.getProducts(limit: _limit, offset: _offset);
      _products = fetched;
      _offset += _limit;
      _hasMore = fetched.length >= _limit;
      debugPrint('CatalogViewModel: Loaded ${_products.length} products (initial), hasMore=$_hasMore');
    } on HttpException catch (e) {
      if (e is NetworkException) {
        _isServerUnavailable = true;
        debugPrint('CatalogViewModel: Network error: $e');
      } else if (e.statusCode >= 500) {
        _isServerUnavailable = true;
        debugPrint('CatalogViewModel: Server error: $e');
      } else {
        _error = e.toString();
        debugPrint('CatalogViewModel: HTTP error: $e');
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('CatalogViewModel error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load more products (append to existing list)
  Future<void> loadMoreProducts() async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();
    try {
      debugPrint('CatalogViewModel: Fetching offset=$_offset, limit=$_limit');
      final fetched = await _productRepository.getProducts(limit: _limit, offset: _offset);
      debugPrint('CatalogViewModel: Received ${fetched.length} products from API');
      _products.addAll(fetched);
      _offset += _limit;
      _hasMore = fetched.length >= _limit;
      debugPrint('CatalogViewModel: Loaded additional ${fetched.length}, total ${_products.length}, hasMore=$_hasMore');
    } on HttpException catch (e) {
      if (e is NetworkException) {
        _isServerUnavailable = true;
        debugPrint('CatalogViewModel: Network error: $e');
      } else if (e.statusCode >= 500) {
        _isServerUnavailable = true;
        debugPrint('CatalogViewModel: Server error: $e');
      } else {
        _loadMoreError = e.toString();
        debugPrint('CatalogViewModel loadMore error: $e');
      }
    } catch (e) {
      _loadMoreError = e.toString();
      debugPrint('CatalogViewModel loadMore error: $e');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Retry loading more after a failure
  Future<void> retryLoadMore() async {
    _loadMoreError = null;
    notifyListeners();
    await loadMoreProducts();
  }

  Product? _selectedProduct;
  Product? get selectedProduct => _selectedProduct;

  Future<void> loadProductDetails(String id) async {
    _isLoading = true;
    _error = null;
    _isServerUnavailable = false;
    notifyListeners();

    try {
      _selectedProduct = await _productRepository.getProduct(id);
    } on HttpException catch (e) {
      if (e is NetworkException) {
        _isServerUnavailable = true;
        debugPrint('CatalogViewModel: Network error: $e');
      } else if (e.statusCode >= 500) {
        _isServerUnavailable = true;
        debugPrint('CatalogViewModel: Server error: $e');
      } else {
        _error = e.toString();
        debugPrint('CatalogViewModel: HTTP error: $e');
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('CatalogViewModel error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearServerError() {
    _isServerUnavailable = false;
    _error = null;
    notifyListeners();
  }
}
