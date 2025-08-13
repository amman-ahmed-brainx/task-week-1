import 'package:dartz/dartz.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/iap_repository.dart';
import '../datasources/iap_data_source.dart';

class IAPRepositoryImpl implements IAPRepository {
  final IAPDataSource dataSource;

  IAPRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, List<ProductEntity>>> getProducts() async {
    try {
      final products = await dataSource.getProducts();
      return Right(products);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> purchaseProduct(String productId) async {
    try {
      final result = await dataSource.purchaseProduct(productId);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> restorePurchases() async {
    try {
      final result = await dataSource.restorePurchases();
      return Right(result);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> verifyPurchase(String productId) async {
    try {
      final result = await dataSource.verifyPurchase(productId);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Stream<PurchaseStatus> get purchaseStream => dataSource.purchaseStream;
}
