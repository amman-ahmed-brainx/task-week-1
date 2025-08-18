import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/constants/dummy_data.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  @override
  Future<Either<Failure, List<Product>>> getProducts() async {
    try {      
      final products = dummyProducts.map((json) => Product.fromJson(json)).toList();
      return Right(products);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById(String productId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      final productData = dummyProducts.firstWhere(
        (product) => product['id'] == productId,
        orElse: () => throw Exception('Product not found'),
      );
      
      final product = Product.fromJson(productData);
      return Right(product);
    } catch (e) {
      if (e.toString().contains('Product not found')) {
        return Left(ProductNotFoundFailure('Product with ID $productId not found'));
      }
      return Left(ServerFailure(e.toString()));
    }
  }
}
