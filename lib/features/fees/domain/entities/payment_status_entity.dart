class PaymentStatusEntity {
  final String paymentId;
  final String status;
  final double amount;
  final String currency;

  const PaymentStatusEntity({
    required this.paymentId,
    required this.status,
    required this.amount,
    required this.currency,
  });

  bool get isCompleted => status.toUpperCase() == 'COMPLETED';
  bool get isFailed => status.toUpperCase() == 'FAILED';
  bool get isPending => status.toUpperCase() == 'PENDING';
}
