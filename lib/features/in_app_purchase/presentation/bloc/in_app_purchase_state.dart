part of 'in_app_purchase_bloc.dart';

abstract class InAppPurchaseState extends Equatable {
  const InAppPurchaseState();

  @override
  List<Object> get props => [];
}

class InAppPurchaseInitial extends InAppPurchaseState {}

class InAppPurchaseLoading extends InAppPurchaseState {}

class ProductsLoaded extends InAppPurchaseState {
  final List<ProductEntity> products;

  const ProductsLoaded(this.products);

  @override
  List<Object> get props => [products];
}

class PurchaseLoading extends InAppPurchaseState {}

class PurchaseSuccess extends InAppPurchaseState {}

class PurchaseError extends InAppPurchaseState {
  final String message;

  const PurchaseError(this.message);

  @override
  List<Object> get props => [message];
}

class RestorePurchasesSuccess extends InAppPurchaseState {}
