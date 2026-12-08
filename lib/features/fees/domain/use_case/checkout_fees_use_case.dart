import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../entities/fee_checkout_entity.dart';
import '../repo/fees_repo.dart';

class CheckoutFeesParams {
  final double saleAmount;
  final String? adReference;

  const CheckoutFeesParams({
    required this.saleAmount,
    this.adReference,
  });
}

class CheckoutFeesUseCase
    extends UseCaseParam<FeeCheckoutEntity, CheckoutFeesParams> {
  final FeesRepo feesRepo;

  CheckoutFeesUseCase(this.feesRepo);

  @override
  Future<Either<Failure, FeeCheckoutEntity>> call(CheckoutFeesParams param) {
    return feesRepo.checkoutFees(
      saleAmount: param.saleAmount,
      adReference: param.adReference,
    );
  }
}
