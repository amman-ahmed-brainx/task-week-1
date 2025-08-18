import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/cart_item.dart';
import '../../../products/domain/entities/product.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends HydratedBloc<CartEvent, CartState> {
  CartBloc() : super(const CartState(items: [])) {
    on<AddToCart>(_onAddToCart);
    on<RemoveFromCart>(_onRemoveFromCart);
    on<UpdateQuantity>(_onUpdateQuantity);
    on<ClearCart>(_onClearCart);
  }

  void _onAddToCart(AddToCart event, Emitter<CartState> emit) {
    final existingItem = state.items.firstWhere(
      (item) => item.productId == event.product.id,
      orElse:
          () => CartItem(
            id: DateTime.now().toString(),
            productId: event.product.id,
            name: event.product.name,
            price: event.product.price,
            imageUrl: event.product.imageUrl,
            quantity: 0,
          ),
    );

    final updatedItem = existingItem.copyWith(quantity: existingItem.quantity + 1);

    final updatedItems =
        List<CartItem>.from(state.items)
          ..removeWhere((item) => item.productId == event.product.id)
          ..add(updatedItem);

    emit(CartState(items: updatedItems));
  }

  void _onRemoveFromCart(RemoveFromCart event, Emitter<CartState> emit) {
    final updatedItems = List<CartItem>.from(state.items)..removeWhere((item) => item.id == event.itemId);

    emit(CartState(items: updatedItems));
  }

  void _onUpdateQuantity(UpdateQuantity event, Emitter<CartState> emit) {
    if (event.quantity < 1) {
      add(RemoveFromCart(event.itemId));
      return;
    }

    final updatedItems =
        state.items.map((item) {
          if (item.id == event.itemId) {
            return item.copyWith(quantity: event.quantity);
          }
          return item;
        }).toList();

    emit(CartState(items: updatedItems));
  }

  void _onClearCart(ClearCart event, Emitter<CartState> emit) {
    emit(const CartState(items: []));
  }

  @override
  CartState? fromJson(Map<String, dynamic> json) {
    return CartState.fromJson(json);
  }

  @override
  Map<String, dynamic>? toJson(CartState state) {
    return state.toJson();
  }
}
