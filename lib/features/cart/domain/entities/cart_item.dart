import 'package:equatable/equatable.dart';

class CartItem extends Equatable {
  final String id;
  final String productId;
  final String name;
  final double price;
  final String imageUrl;
  final int quantity;

  const CartItem({required this.id, required this.productId, required this.name, required this.price, required this.imageUrl, required this.quantity});

  CartItem copyWith({String? id, String? productId, String? name, double? price, String? imageUrl, int? quantity}) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'productId': productId, 'name': name, 'price': price, 'imageUrl': imageUrl, 'quantity': quantity};
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] as String,
      productId: json['productId'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String,
      quantity: json['quantity'] as int,
    );
  }

  @override
  List<Object?> get props => [id, productId, name, price, imageUrl, quantity];

  double get total => price * quantity;
}
