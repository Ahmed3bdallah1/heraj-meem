import '../../../../config/api_path.dart';
import '../../../../core/service/webservice/dio_helper.dart';
import '../models/fee_checkout_model.dart';
import '../models/payment_status_model.dart';

abstract class FeesDataSource {
  Future<FeeCheckoutModel> checkoutFees({
    required double saleAmount,
    String? adReference,
  });

  Future<PaymentStatusModel> getPaymentStatus(String paymentId);
}

class FeesDataSourceImpl implements FeesDataSource {
  final ApiService apiService;

  FeesDataSourceImpl({required this.apiService});

  @override
  Future<FeeCheckoutModel> checkoutFees({
    required double saleAmount,
    String? adReference,
  }) async {
    final trimmedRef = adReference?.trim();
    final body = <String, dynamic>{
      'saleAmount': saleAmount,
      if (trimmedRef != null && trimmedRef.isNotEmpty)
        'adReference': trimmedRef,
    };

    final res = await apiService.post(
      url: ApiPath.feesCheckout,
      requestBody: body,
      returnDataOnly: false,
    );

    return FeeCheckoutModel.fromJson(res as Map<String, dynamic>);
  }

  @override
  Future<PaymentStatusModel> getPaymentStatus(String paymentId) async {
    final res = await apiService.get(
      url: ApiPath.paymentDetails(paymentId),
      returnDataOnly: false,
    );

    return PaymentStatusModel.fromJson(res as Map<String, dynamic>);
  }
}
