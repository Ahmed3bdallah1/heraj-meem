import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../entities/fee_checkout_entity.dart';
import '../entities/payment_status_entity.dart';

abstract class FeesRepo {
  Future<Either<Failure, FeeCheckoutEntity>> checkoutFees({
    required double saleAmount,
    String? adReference,
  });

  Future<Either<Failure, PaymentStatusEntity>> getPaymentStatus(
    String paymentId,
  );
}
