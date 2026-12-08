class FeeCheckoutEntity {
  final String paymentId;
  final double feeAmount;
  final String currency;
  final String redirectUrl;
  final String status;

  const FeeCheckoutEntity({
    required this.paymentId,
    required this.feeAmount,
    required this.currency,
    required this.redirectUrl,
    required this.status,
  });
}
