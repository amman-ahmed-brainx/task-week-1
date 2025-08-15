import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:task_week_1/core/utils/logger/logger.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/purchase_status.dart';
import '../../domain/usecases/get_products.dart';
import '../../domain/usecases/purchase_product.dart';
import '../../domain/usecases/restore_purchases.dart';
import '../../../../core/usecases/usecase.dart';

part 'in_app_purchase_event.dart';
part 'in_app_purchase_state.dart';

class InAppPurchaseBloc extends Bloc<InAppPurchaseEvent, InAppPurchaseState> {
  final GetProductsUseCase getProducts;
  final PurchaseProductUseCase purchaseProduct;
  final RestorePurchasesUseCase restorePurchases;
  late StreamSubscription<PurchaseStatusEntityEnum> _purchaseSubscription;

  InAppPurchaseBloc({required this.getProducts, required this.purchaseProduct, required this.restorePurchases}) : super(InAppPurchaseInitial()) {
    on<LoadProducts>(_onLoadProducts);
    on<PurchaseProduct>(_onPurchaseProduct);
    on<RestorePurchases>(_onRestorePurchases);
  }

  Future<void> _onLoadProducts(LoadProducts event, Emitter<InAppPurchaseState> emit) async {
    emit(InAppPurchaseLoading());
    Log.d(runtimeType, 'Loading IAP products...');
    final result = await getProducts(NoParams());
    result.fold(
      (failure) {
        Log.e(runtimeType, 'Failed to load products: $failure');
        emit(PurchaseError('Failed to load products'));
      },
      (products) {
        Log.d(runtimeType, 'Successfully loaded ${products.length} products');
        emit(ProductsLoaded(products));
      },
    );
  }

  Future<void> _onPurchaseProduct(PurchaseProduct event, Emitter<InAppPurchaseState> emit) async {
    final List<ProductEntity> currentProducts =
        state is ProductsLoaded
            ? (state as ProductsLoaded).products
            : state is PurchaseLoading
            ? (state as PurchaseLoading).products
            : const [];

    Log.d(runtimeType, 'Initiating purchase for product: ${event.productId}');
    emit(PurchaseLoading(productId: event.productId, products: currentProducts));

    final result = await purchaseProduct(event.productId);
    result.fold(
      (failure) {
        Log.e(runtimeType, 'Purchase failed for ${event.productId}: $failure');
        emit(PurchaseError('Purchase failed'));
        emit(ProductsLoaded(currentProducts));
      },
      (success) {
        final coinAmount = int.tryParse(event.productId.split('_').last) ?? 0;
        Log.d(runtimeType, 'Purchase successful for ${event.productId}, adding $coinAmount coins');
        emit(PurchaseSuccess(coinAmount: coinAmount));
        emit(ProductsLoaded(currentProducts));
      },
    );
  }

  Future<void> _onRestorePurchases(RestorePurchases event, Emitter<InAppPurchaseState> emit) async {
    final List<ProductEntity> currentProducts =
        state is ProductsLoaded
            ? (state as ProductsLoaded).products
            : state is PurchaseLoading
            ? (state as PurchaseLoading).products
            : const [];

    emit(PurchaseLoading(productId: '', products: currentProducts));

    final result = await restorePurchases(NoParams());
    result.fold(
      (failure) {
        emit(PurchaseError('Restore failed'));
        emit(ProductsLoaded(currentProducts));
      },
      (success) {
        emit(RestorePurchasesSuccess());
        emit(ProductsLoaded(currentProducts));
      },
    );
    result.fold((failure) => emit(PurchaseError('Restore failed')), (success) => emit(RestorePurchasesSuccess()));
  }

  @override
  Future<void> close() {
    Log.d(runtimeType, 'Closing InAppPurchaseBloc');
    _purchaseSubscription.cancel();
    return super.close();
  }
}
