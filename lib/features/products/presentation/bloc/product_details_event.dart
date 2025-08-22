part of 'product_details_bloc.dart';

abstract class ProductDetailsEvent extends Equatable {
  const ProductDetailsEvent();

  @override
  List<Object> get props => [];
}

class LoadProductDetails extends ProductDetailsEvent {
  final String productId;

  const LoadProductDetails(this.productId);

  @override
  List<Object> get props => [productId];
}

class RefreshProductDetails extends ProductDetailsEvent {
  final String productId;

  const RefreshProductDetails(this.productId);

  @override
  List<Object> get props => [productId];
}
