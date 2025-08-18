import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/iap_repository.dart';

class PurchaseProductUseCase implements UseCase<bool, String> {
  final IAPRepository repository;

  PurchaseProductUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String productId) {
    return repository.purchaseProduct(productId);
  }
}
