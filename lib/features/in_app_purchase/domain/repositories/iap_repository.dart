import 'package:dartz/dartz.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../../../core/error/failures.dart';
import '../entities/product.dart';

abstract class IAPRepository {
  Future<Either<Failure, List<ProductEntity>>> getProducts();

  Future<Either<Failure, bool>> purchaseProduct(String productId);

  Future<Either<Failure, bool>> restorePurchases();

  Future<Either<Failure, bool>> verifyPurchase(String productId);

  Stream<PurchaseStatus> get purchaseStream;
}
