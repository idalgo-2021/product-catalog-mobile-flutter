import '../../domain/models/domain_models.dart';

class TokenResponse {
  final String accessToken;
  final String refreshToken;

  TokenResponse({required this.accessToken, required this.refreshToken});

  factory TokenResponse.fromJson(Map<String, dynamic> json) {
    return TokenResponse(
      accessToken: json['access_token'],
      refreshToken: json['refresh_token'],
    );
  }
}

class ProductApiModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String currency;
  final List<ImageApiModel>? images;
  final ImageApiModel? thumbnail;
  final Map<String, dynamic>? attributes;

  ProductApiModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    this.images,
    this.thumbnail,
    this.attributes,
  });

  factory ProductApiModel.fromJson(Map<String, dynamic> json) {
    return ProductApiModel(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      price: json['price'] is String ? double.parse(json['price']) : (json['price'] as num).toDouble(),
      currency: json['currency'] ?? 'USD',
      images: (json['images'] as List?)
          ?.map((e) => ImageApiModel.fromJson(e))
          .toList(),
      thumbnail: json['thumbnail'] != null
          ? ImageApiModel.fromJson(json['thumbnail'])
          : null,
      attributes: json['attributes'],
    );
  }

  Product toDomain() {
    return Product(
      id: id,
      name: name,
      description: description,
      price: price,
      currency: currency,
      imageUrl: thumbnail?.url ?? (images != null && images!.isNotEmpty ? images!.first.url : null),
      images: images?.map((e) => e.url).toList() ?? [],
      attributes: attributes?.map((k, v) => MapEntry(k, v.toString())) ?? {},
    );
  }
}

class ImageApiModel {
  final String url;
  final int? width;
  final int? height;

  ImageApiModel({required this.url, this.width, this.height});

  factory ImageApiModel.fromJson(Map<String, dynamic> json) {
    return ImageApiModel(
      url: json['url'],
      width: json['width'],
      height: json['height'],
    );
  }
}

class OrderApiModel {
  final String id;
  final String userId;
  final String status;
  final double total;
  final String currency;
  final List<OrderItemApiModel> items;
  final String createdAt;

  OrderApiModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.total,
    required this.currency,
    required this.items,
    required this.createdAt,
  });

  factory OrderApiModel.fromJson(Map<String, dynamic> json) {
    return OrderApiModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      status: json['status'] ?? 'pending',
      total: json['total'] is String ? double.tryParse(json['total']) ?? 0.0 : (json['total'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] ?? 'USD',
      items: (json['items'] as List?)
              ?.map((e) => OrderItemApiModel.fromJson(e))
              .toList() ??
          [],
      createdAt: json['created_at'] ?? DateTime.now().toIso8601String(),
    );
  }

  Order toDomain() {
    return Order(
      id: id,
      userId: userId,
      status: OrderStatus.fromString(status),
      total: total,
      currency: currency,
      items: items.map((e) => e.toDomain()).toList(),
      createdAt: DateTime.tryParse(createdAt) ?? DateTime.now(),
    );
  }
}

class OrderItemApiModel {
  final String productId;
  final int quantity;
  final double price;

  OrderItemApiModel({
    required this.productId,
    required this.quantity,
    required this.price,
  });

  factory OrderItemApiModel.fromJson(Map<String, dynamic> json) {
    return OrderItemApiModel(
      productId: json['product_id'] ?? '',
      quantity: json['quantity'] ?? 0,
      price: json['price'] is String ? double.tryParse(json['price']) ?? 0.0 : (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }

  OrderItem toDomain() {
    return OrderItem(
      productId: productId,
      quantity: quantity,
      price: price,
    );
  }
}

class ErrorInfo {
  final String code;
  final String message;

  ErrorInfo({required this.code, required this.message});

  factory ErrorInfo.fromJson(Map<String, dynamic> json) {
    return ErrorInfo(
      code: json['code'] ?? '',
      message: json['message'] ?? '',
    );
  }
}
