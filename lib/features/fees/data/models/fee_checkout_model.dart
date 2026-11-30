import '../../domain/entities/fee_checkout_entity.dart';

class FeeCheckoutModel extends FeeCheckoutEntity {
  const FeeCheckoutModel({
    required super.paymentId,
    required super.feeAmount,
    required super.currency,
    required super.redirectUrl,
    required super.status,
  });

  factory FeeCheckoutModel.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return FeeCheckoutModel(
      paymentId: (payload['paymentId'] ?? payload['id'] ?? '').toString(),
      feeAmount: _parseDouble(payload['feeAmount'] ?? payload['amount']),
      currency: (payload['currency'] ?? 'SAR').toString(),
      redirectUrl: (payload['redirectUrl'] ?? '').toString(),
      status: (payload['status'] ?? 'PENDING').toString(),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}
