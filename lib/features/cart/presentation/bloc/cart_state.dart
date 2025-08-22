part of 'cart_bloc.dart';

class CartState extends Equatable {
  final List<CartItem> items;

  const CartState({required this.items});

  double get total => items.fold(0, (sum, item) => sum + item.total);

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  @override
  List<Object> get props => [items];

  CartState copyWith({List<CartItem>? items}) {
    return CartState(items: items ?? this.items);
  }

  Map<String, dynamic> toJson() {
    return {'items': items.map((item) => item.toJson()).toList()};
  }

  factory CartState.fromJson(Map<String, dynamic> json) {
    return CartState(items: (json['items'] as List).map((item) => CartItem.fromJson(item as Map<String, dynamic>)).toList());
  }
}
