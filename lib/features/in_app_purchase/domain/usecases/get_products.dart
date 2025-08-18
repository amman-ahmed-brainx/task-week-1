import 'package:dartz/dartz.dart';
import 'package:task_week_1/features/in_app_purchase/domain/entities/product.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/iap_repository.dart';

class GetProductsUseCase implements UseCase<List<ProductEntity>, NoParams> {
  final IAPRepository repository;

  GetProductsUseCase(this.repository);

  @override
  Future<Either<Failure, List<ProductEntity>>> call(NoParams params) {
    return repository.getProducts();
  }
}
