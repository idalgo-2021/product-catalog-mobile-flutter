//lib/domain/model/domain_models.dart
enum OrderStatus {
  pending,
  confirmed,
  shipped,
  delivered,
  cancelled;

  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => OrderStatus.pending,
    );
  }
}

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String currency;
  final String? imageUrl;
  final List<String> images;
  final Map<String, String> attributes;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    this.imageUrl,
    this.images = const [],
    this.attributes = const {},
  });

}

class OrderItem {
  final String productId;
  final String? productName; // Helper for UI
  final int quantity;
  final double price;

  OrderItem({
    required this.productId,
    this.productName,
    required this.quantity,
    required this.price,
  });

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'quantity': quantity,
      'price': price,
    };
  }
}

class Order {
  final String id;
  final String userId;
  final OrderStatus status;
  final double total;
  final String currency;
  final List<OrderItem> items;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.userId,
    required this.status,
    required this.total,
    required this.currency,
    required this.items,
    required this.createdAt,
  });
}

class User {
  final String id;
  final String email;

  User({
    required this.id,
    required this.email,
  });
}
