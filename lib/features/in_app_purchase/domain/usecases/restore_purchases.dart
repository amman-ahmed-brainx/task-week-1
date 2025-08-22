import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/iap_repository.dart';

class RestorePurchasesUseCase implements UseCase<bool, NoParams> {
  final IAPRepository repository;

  RestorePurchasesUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(NoParams params) {
    return repository.restorePurchases();
  }
}
