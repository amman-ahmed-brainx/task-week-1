part of 'in_app_purchase_bloc.dart';

abstract class InAppPurchaseEvent extends Equatable {
  const InAppPurchaseEvent();

  @override
  List<Object> get props => [];
}

class LoadProducts extends InAppPurchaseEvent {}

class PurchaseProduct extends InAppPurchaseEvent {
  final String productId;

  const PurchaseProduct(this.productId);

  @override
  List<Object> get props => [productId];
}

class RestorePurchases extends InAppPurchaseEvent {}
