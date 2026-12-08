import '../../domain/entities/payment_status_entity.dart';

class PaymentStatusModel extends PaymentStatusEntity {
  const PaymentStatusModel({
    required super.paymentId,
    required super.status,
    required super.amount,
    required super.currency,
  });

  factory PaymentStatusModel.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return PaymentStatusModel(
      paymentId: (payload['paymentId'] ?? payload['id'] ?? '').toString(),
      status: (payload['status'] ?? 'PENDING').toString(),
      amount: _parseDouble(payload['amount'] ?? payload['feeAmount']),
      currency: (payload['currency'] ?? 'SAR').toString(),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}
