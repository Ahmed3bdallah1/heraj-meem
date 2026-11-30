import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../entities/payment_status_entity.dart';
import '../repo/fees_repo.dart';

class GetPaymentStatusUseCase
    extends UseCaseParam<PaymentStatusEntity, String> {
  final FeesRepo feesRepo;

  GetPaymentStatusUseCase(this.feesRepo);

  @override
  Future<Either<Failure, PaymentStatusEntity>> call(String paymentId) {
    return feesRepo.getPaymentStatus(paymentId);
  }
}
