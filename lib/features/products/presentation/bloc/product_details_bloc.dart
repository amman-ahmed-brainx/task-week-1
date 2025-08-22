import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_product_by_id_usecase.dart';
import '../../../../core/error/failures.dart';

part 'product_details_event.dart';
part 'product_details_state.dart';

class ProductDetailsBloc extends Bloc<ProductDetailsEvent, ProductDetailsState> {
  final GetProductByIdUseCase getProductById;

  ProductDetailsBloc({required this.getProductById}) : super(ProductDetailsInitial()) {
    on<LoadProductDetails>(_onLoadProductDetails);
    on<RefreshProductDetails>(_onRefreshProductDetails);
  }

  Future<void> _onLoadProductDetails(LoadProductDetails event, Emitter<ProductDetailsState> emit) async {
    emit(ProductDetailsLoading());
    await _loadProduct(event.productId, emit);
  }

  Future<void> _onRefreshProductDetails(RefreshProductDetails event, Emitter<ProductDetailsState> emit) async {
    if (state is ProductDetailsLoaded) {
      emit(ProductDetailsRefreshing((state as ProductDetailsLoaded).product));
    } else {
      emit(ProductDetailsLoading());
    }
    await _loadProduct(event.productId, emit);
  }

  Future<void> _loadProduct(String productId, Emitter<ProductDetailsState> emit) async {
    final result = await getProductById(GetProductByIdParams(productId: productId));
    result.fold(
      (failure) {
        if (failure is ProductNotFoundFailure) {
          emit(ProductDetailsNotFound(productId));
        } else {
          emit(ProductDetailsError(failure.message ?? 'Unknown error occurred'));
        }
      },
      (product) => emit(ProductDetailsLoaded(product)),
    );
  }
}
