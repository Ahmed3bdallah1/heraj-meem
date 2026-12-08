import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/fee_checkout_entity.dart';
import '../../domain/entities/payment_status_entity.dart';
import '../../domain/repo/fees_repo.dart';
import '../data_source/fees_data_source.dart';

class FeesRepoImp implements FeesRepo {
  final FeesDataSource dataSource;

  FeesRepoImp({required this.dataSource});

  @override
  Future<Either<Failure, FeeCheckoutEntity>> checkoutFees({
    required double saleAmount,
    String? adReference,
  }) async {
    try {
      final result = await dataSource.checkoutFees(
        saleAmount: saleAmount,
        adReference: adReference,
      );
      return Right(result);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(GeneralError(e));
    }
  }

  @override
  Future<Either<Failure, PaymentStatusEntity>> getPaymentStatus(
    String paymentId,
  ) async {
    try {
      final result = await dataSource.getPaymentStatus(paymentId);
      return Right(result);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(GeneralError(e));
    }
  }
}
